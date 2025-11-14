import requests
from requests.auth import HTTPBasicAuth
import json
from jsonpath_ng import jsonpath, parse
import argparse
from time import time
import urllib3
import sys

def main():
    """Main function to made entries into cassandra table - Configuration Table"""
    #supresss warnings when REST call is made.
    urllib3.disable_warnings(urllib3.exceptions.InsecureRequestWarning)
    try:
        start_time = time()
        # Update Manually the environment variable from "DEV", "TEST", "SIT", "QA", "PROD"
        parser = argparse.ArgumentParser()
        parser.add_argument('-e', help='Environment name[dev02,ipl-apigateway-dev01,ipl-apigateway-ptr01,ipl-apigateway-int01,apigateway-dev,apigateway-test]')
        parser.add_argument('-g', help='Group name[DEV-SGN/DEV-IPL for nrms04/(apigw-interpol/apigw-schengen) for apigateway-dev]')
        parser.add_argument('-u', help='username')
        parser.add_argument('-p', help='password')
        sys_args=sys.argv
        args = parser.parse_args()
        print(args)
        env=args.e
        group=args.g
        un=args.u
        passwd=args.p
        print('Environment--', env)
        if len(sys_args)==9:
            #Get the configuration
            print("args checked")
            app_settings = config(args,env,un,passwd)
        else:
            print("CLI Arguments length mismatch")
            
        if un != "admin" or passwd != "changeme":
            sys.exit("Please check your credentials"), 1
        else:
            pass
   
        #Get the APIs List from the ConfigurationTable from SIT env
        table_data = get_table_data(app_settings, env)
        #print(table_data)
        # Update the Configuration Table
        status_code = None
        if table_data:
            updated_entries, status_code = update_ConfigurationTable(table_data, env, app_settings,group)
            print("status code--",status_code)
            if (status_code == 201):
                stop_time = time()
                print(f'Time taken to update ConfigurationTable in {env} Environment--',stop_time-start_time," seconds.")
                return f"Entries done in Configuration Table for {updated_entries} entries with status code {status_code}."
            #print error according to status code
            elif status_code==204:
                print("KPS data deleted because it was already existing")
            elif status_code == 403:
                print("Not Authorized while updating table.")
            elif status_code == 401:
                print("Enter correct login details while updating table.")
            elif status_code == 404:
                print("Wrong anm_kps_url while updating Table.")
            elif status_code == 500:
                print("Cassandra Host might be Down.")
            else:
                print("Error in update_ConfigurationTable.")
            return 0
    except Exception as e:
        print(e)
        return 0

def config(cli_args,env,un,passwd):
    """ Read the user configurations from config file"""
    try:
        #read user config details
        config = "./env_config.json"
        with open(config, 'r') as f:
            content = f.read()
            config_settings = json.loads(content)
            #print(config_settings)

        config_settings['username'] = un
        config_settings['password'] = passwd
        #print(config_settings)
        return config_settings

    except Exception as e :
        #print Error/Exception
        print('Error in reading config--',e)
        return 0

def get_table_data(config_settings, env:str=None):
    """Read the entries from kps_table_entries.json file fetched from AcessTable in SIT environment"""

    try:
        input_json = './kps_table_entries.json'
        with open(input_json, 'r') as f:
            content = f.read()
            json_data = json.loads(content)
            return json_data["results"]
    except Exception as e:
        print("error in data reading in json")

def update_ConfigurationTable(data_from_sit, env, config_settings,group):
    print("updateTriggered")
    print(config_settings)
    entry_count = 0
    post_anm_kps_url = None
    instance_id = None
    get_anm_kps_url = None
    print(f'Total Entries in the KPS to be made in {env}', len(data_from_sit))
    try:
        # Edit the base url for the environment update needs to be done.
        # sandbox ssg
        if env == "axway-dev":
             #Get the instance name from topology
            topology_url = config_settings["env"]["ssg-os-axway-dev"]["anm_topology_url"]
            instance_id = fetch_instance(topology_url,config_settings,group)
            if instance_id:
                post_anm_kps_url = config_settings["env"]["ssg-os-axway-dev"]["anm_kps_baseurl"]+f"api/router/service/{instance_id}/api/kps/cfg"
                get_anm_kps_url = post_anm_kps_url
                # set delete kps url to perform deletion of locked entries
                get_lock_entries_url = config_settings["env"]["ssg-os-axway-dev"]["anm_kps_baseurl"]+f"api/router/service/{instance_id}/api/kps/dcache"  
        # dev01 ssg
        elif env == "apigateway-dev01":
              #Get the instance name from topology
            topology_url = config_settings["env"]["ssg-os-apigateway-dev01"]["anm_topology_url"]
            instance_id = fetch_instance(topology_url,config_settings,group)
            if instance_id:
                post_anm_kps_url = config_settings["env"]["ssg-os-apigateway-dev01"]["anm_kps_baseurl"]+f"api/router/service/{instance_id}/api/kps/cfg"
                get_anm_kps_url = post_anm_kps_url
                # set delete kps url to perform deletion of locked entries
                get_lock_entries_url = config_settings["env"]["ssg-os-apigateway-dev01"]["anm_kps_baseurl"]+f"api/router/service/{instance_id}/api/kps/dcache"
        # dev02 ssg
        elif env == "ssg-vm-dev02-axgw02":
              #Get the instance name from topology
            topology_url = config_settings["env"]["ssg-vm-dev02-axgw02"]["anm_topology_url"]
            instance_id = fetch_instance(topology_url,config_settings,group)
            if instance_id:
                post_anm_kps_url = config_settings["env"]["ssg-vm-dev02-axgw02"]["anm_kps_baseurl"]+f"api/router/service/{instance_id}/api/kps/cfg"
                get_anm_kps_url = post_anm_kps_url
                # set delete kps url to perform deletion of locked entries
                get_lock_entries_url = config_settings["env"]["ssg-vm-dev02-axgw02"]["anm_kps_baseurl"]+f"api/router/service/{instance_id}/api/kps/dcache"

        # dev01 ssg
        elif env == "ssg-vm-dev02-axgw01":
              #Get the instance name from topology
            topology_url = config_settings["env"]["ssg-vm-dev02-axgw01"]["anm_topology_url"]
            instance_id = fetch_instance(topology_url,config_settings,group)
            if instance_id:
                post_anm_kps_url = config_settings["env"]["ssg-vm-dev02-axgw01"]["anm_kps_baseurl"]+f"api/router/service/{instance_id}/api/kps/cfg"
                get_anm_kps_url = post_anm_kps_url
                # set delete kps url to perform deletion of locked entries
                get_lock_entries_url = config_settings["env"]["ssg-vm-dev02-axgw01"]["anm_kps_baseurl"]+f"api/router/service/{instance_id}/api/kps/dcache"
                
        # dri dev
        elif env == "apigateway-dev":
              #Get the instance name from topology
            topology_url = config_settings["env"]["dri-os-apigateway-dev"]["anm_topology_url"]
            instance_id = fetch_instance(topology_url,config_settings,group)
            if instance_id:
                post_anm_kps_url = config_settings["env"]["dri-os-apigateway-dev"]["anm_kps_baseurl"]+f"api/router/service/{instance_id}/api/kps/cfg"
                get_anm_kps_url = post_anm_kps_url
                # set delete kps url to perform deletion of locked entries
                get_lock_entries_url = config_settings["env"]["dri-os-apigateway-dev"]["anm_kps_baseurl"]+f"api/router/service/{instance_id}/api/kps/dcache"
        # dri tst
        elif env == "apigateway-tst":
              #Get the instance name from topology
            topology_url = config_settings["env"]["dri-os-apigateway-tst"]["anm_topology_url"]
            instance_id = fetch_instance(topology_url,config_settings,group)
            if instance_id:
                post_anm_kps_url = config_settings["env"]["dri-os-apigateway-tst"]["anm_kps_baseurl"]+f"api/router/service/{instance_id}/api/kps/cfg"
                get_anm_kps_url = post_anm_kps_url
                 # set delete kps url to perform deletion of locked entries
                get_lock_entries_url = config_settings["env"]["dri-os-apigateway-tst"]["anm_kps_baseurl"]+f"api/router/service/{instance_id}/api/kps/dcache"
                
        
        #ipl-apigateway-ptr01
        elif env == "ipl-apigateway-ptr01":
            #Get the instance name from topology
            topology_url = config_settings["env"]["ssg-os-apigateway-ptr01"]["anm_topology_url"]
            instance_id = fetch_instance(topology_url,config_settings,group)
            if instance_id:
                post_anm_kps_url = config_settings["env"]["ssg-os-apigateway-ptr01"]["anm_kps_baseurl"]+f"api/router/service/{instance_id}/api/kps/cfg"
                get_anm_kps_url = post_anm_kps_url
                # set delete kps url to perform deletion of locked entries
                get_lock_entries_url = config_settings["env"]["ssg-os-apigateway-ptr01"]["anm_kps_baseurl"]+f"api/router/service/{instance_id}/api/kps/dcache"
                
        elif env == "ipl-apigateway-int01":
            #Get the instance name from topology
            topology_url = config_settings["env"]["ssg-os-apigateway-int01"]["anm_topology_url"]
            instance_id = fetch_instance(topology_url,config_settings,group)
            if instance_id:
                post_anm_kps_url = config_settings["env"]["ssg-os-apigateway-int01"]["anm_kps_baseurl"]+f"api/router/service/{instance_id}/api/kps/cfg"
                get_anm_kps_url = post_anm_kps_url
                
                # set delete kps url and get kps url to perform deletion of locked entries
                get_lock_entries_url = config_settings["env"]["ssg-os-apigateway-int01"]["anm_kps_baseurl"]+f"api/router/service/{instance_id}/api/kps/dcache"
                
        else:
            print("No environment has been choosen for KPS update.")
        # Get the KPS Data and update it if it doesn't exist
        # Rest API call to fetch the KPS data
        username = config_settings['username'].rstrip()
        password = config_settings['password'].rstrip()
        response_get = requests.request("GET", get_anm_kps_url, auth=(username,password),verify=False)
        data=response_get.json()
        
        # Fetch data from dcache to check for locked entries
        print("Delete lock entries if exist otherwise bypass")
        response_dcache = requests.request("GET", get_lock_entries_url, auth=(username,password),verify=False)
        data_dcache =response_dcache.json()
        substring="locked_by"
        lock_entry_found=False
        if instance_id:
            print(get_lock_entries_url)
            for i in range(0,len(data_dcache)):
                if substring in data_dcache[i]['cacheKey']:
                    lock_key= data_dcache[i]['cacheKey']
                    delete_lock_entries_url= get_lock_entries_url+'/'+lock_key
                    lock_entry_found=True
                    requests.request("DELETE", delete_lock_entries_url, auth=(username,password),verify=False)
                    print(f"{lock_key} lock deleted")
            if lock_entry_found==False:
                print("No lock entries found to be deleted")
                                 
                
        #print the instance ID
        if(len(data)==0):
            print("data doesn't exist")
            if instance_id:
                print(f'instance-id for {env} ----', instance_id)
                for entry in data_from_sit:
                    payload=json.dumps(entry)
                    username=config_settings['username'].rstrip()
                    password=config_settings['password'].rstrip()
                    print(username,password)
                    print(post_anm_kps_url)
                    #Rest API call to update kps table

                    response = requests.request("POST", post_anm_kps_url, auth=(username,password), json=entry,verify=False)
                    print(response)
                    entry_count += 1
                    # print(update_response.status_code)
                    if response.status_code not in [201,204,200]:
                        print("Entry not updated--",entry,"  count in Entry list--",entry_count, "  status code--",response.status_code)
                
                
                return (entry_count, response.status_code)
                
            else:
                print('No instance Id fetched.')
                return (entry_count, None)
        else:
            print("data exists, deleting KPS data from the KPS table")
            
            if env == "axway-dev":
                target_env = "ssg-os-axway-dev"
            elif env == "apigateway-dev01":
                target_env = "ssg-os-apigateway-dev01"
            elif env == "ssg-vm-dev02-axgw02":
                target_env = "ssg-vm-dev02-axgw02"
            elif env == "ssg-vm-dev02-axgw01":
                target_env = "ssg-vm-dev02-axgw01"
            elif env == "ipl-apigateway-ptr01":
                target_env = "ssg-os-apigateway-ptr01"       
            elif env == "ipl-apigateway-int01":
                target_env = "ssg-os-apigateway-int01"           
            elif env == "apigateway-dev":
                target_env = "dri-os-apigateway-dev"       
            elif env == "apigateway-tst":
                target_env = "dri-os-apigateway-tst"
            
            for entry in range(0,len(data)):
                obj_id=data[entry]["a_id"]
                delete_anm_kps_url=config_settings["env"][target_env]["anm_kps_baseurl"]+f"api/router/service/{instance_id}/api/kps/cfg/{obj_id}"
                username=config_settings['username'].rstrip()
                password=config_settings['password'].rstrip()
                response_delete = requests.request("DELETE", delete_anm_kps_url, auth=(username,password),verify=False)
            print("data deleted, now reinserting the KPS data in the KPS table")
            
            if instance_id:
                print(f'instance-id for {env} ----', instance_id)
                for entry in data_from_sit:
                    payload=json.dumps(entry)
                    username=config_settings['username'].rstrip()
                    password=config_settings['password'].rstrip()
                    #Rest API call to update kps table
                    response = requests.request("POST", post_anm_kps_url, auth=(username,password), json=entry,verify=False)
                    entry_count += 1
                    # print(update_response.status_code)
                    if response.status_code not in [201,204,200]:
                        print("Entry not updated--",entry,"  count in Entry list--",entry_count, "  status code--",response.status_code)
                return (entry_count, response.status_code)
              
             
                
            else:
                print('No instance Id fetched.')
                return (entry_count, None)
         
            
    except Exception as e:
        print(e)  
        return 0

def fetch_instance(anm_topology_url, config_settings,group):
    """Fetch the instance name for the environment"""
    try:
        username = config_settings['username']
        password = config_settings['password']
        #get the instance_id for the environment to be updated.
        username_1=username.rstrip()
        password_1=password.rstrip()
        response = requests.get(anm_topology_url, auth=(username_1, password_1), verify=False)
        data=response.json()
        if response.status_code == 200:
            jsonpath_expression = parse('$.result.groups')
            match = jsonpath_expression.find(data)
            grps=match[0].value
            for i in range(0,len(grps)):
                print(grps[i]['name'])
                if grps[i]['name']==group:
                    instance_id=grps[i]['services'][0]['id']
                    return instance_id
                    
        elif response.status_code == 403:
            print('Error with status 403, Please check cassandra is up otherwise creds used')
        
    except Exception as e:
        print("Error while fetching instance-ID")
        print(e)
        return 0
    
    

if __name__ == '__main__':
    """ Main function call to made entries to Configuration Table """

    entries = main()
    print(entries)
    
