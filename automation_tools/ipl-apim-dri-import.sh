#!/bin/bash

if [[ ${ENV_NAME} == 'DRI_DEV' ]] || [[ ${ENV_NAME} == 'DRI_TST' ]] || [[ ${ENV_NAME} == 'DRI_ACC' ]] || [[ ${ENV_NAME} == 'DRI_PRD' ]]; then
    export env=${ENV_NAME};
else
    export env=${ENV_NAME,,};
fi

  export APIM_PASS_SCHENGEN=$(vault kv get kv/${env}/apigateway/apimanager_schengen | grep $APIM_USERNAME_SCHENGEN | awk '{print $2}')
  export APIM_PASS_INTERPOL=$(vault kv get kv/${env}/apigateway/apimanager_interpol | grep $APIM_USERNAME_INTERPOL | awk '{print $2}')
  export APIM_PASS_EUROPOL=$(vault kv get kv/${env}/apigateway/apimanager_europol | grep $APIM_USERNAME_EUROPOL | awk '{print $2}') 
  
bash +x apim.sh settings import -u $APIM_USERNAME_INTERPOL -p $APIM_PASS_INTERPOL -h $APIM_IPL_HOST -port 443 -c ../env/${OCP_NAMESPACE}/interpol/settings/apimanager-ipl-config.json
ApiKey1=$(vault kv get --field=apikey_NicheApp kv/${env}/apigateway/apimanager_interpol | grep -vE '^[0-9a-f]{
8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}')
ApiKey2=$(vault kv get --field=apikey_SystemApp kv/${env}/apigateway/apimanager_interpol | grep -vE '^[0-9a-f]{
8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}')

if [ -z "$ApiKey1" ] && [ -z "$ApiKey2" ]; then

bash +x apim.sh app delete -n NicheApp -u $APIM_USERNAME_INTERPOL -p $APIM_PASS_INTERPOL -h $APIM_IPL_HOST -port 443  -force
bash +x apim.sh app delete -n SystemApp -u $APIM_USERNAME_INTERPOL -p $APIM_PASS_INTERPOL -h $APIM_IPL_HOST -port 443  -force
bash +x apim.sh api delete -u $APIM_USERNAME_INTERPOL -p $APIM_PASS_INTERPOL -h $APIM_IPL_HOST -port 443 -force
bash +x apim.sh org delete -n AxwayAdmin -u $APIM_USERNAME_INTERPOL -p $APIM_PASS_INTERPOL -h $APIM_IPL_HOST -port 443 -force
bash +x apim.sh org delete -n CaMS -u $APIM_USERNAME_INTERPOL -p $APIM_PASS_INTERPOL -h $APIM_IPL_HOST -port 443 -force
bash +x apim.sh org delete -n NicheRMS -u $APIM_USERNAME_INTERPOL -p $APIM_PASS_INTERPOL -h $APIM_IPL_HOST -port 443 -force
bash +x apim.sh settings import -u $APIM_USERNAME_INTERPOL -p $APIM_PASS_INTERPOL -h $APIM_IPL_HOST -port 443 -c ../env/${OCP_NAMESPACE}/interpol/settings/apimanager-ipl-config.json
bash +x apim.sh org import -u $APIM_USERNAME_INTERPOL -p $APIM_PASS_INTERPOL -h $APIM_IPL_HOST -port 443 -c ../env/${OCP_NAMESPACE}/interpol/orgs/organization_AxwayAdmin.json
bash +x apim.sh org import -u $APIM_USERNAME_INTERPOL -p $APIM_PASS_INTERPOL -h $APIM_IPL_HOST -port 443 -c ../env/${OCP_NAMESPACE}/interpol/orgs/organization_CaMS.json
bash +x apim.sh org import -u $APIM_USERNAME_INTERPOL -p $APIM_PASS_INTERPOL -h $APIM_IPL_HOST -port 443 -c ../env/${OCP_NAMESPACE}/interpol/orgs/organization_NicheRMS.json
bash +x apim.sh api import -u $APIM_USERNAME_INTERPOL -p $APIM_PASS_INTERPOL -h $APIM_IPL_HOST -port 443 -c ../env/${OCP_NAMESPACE}/interpol/apis/api_InterpolAlert.json
bash +x apim.sh api import -u $APIM_USERNAME_INTERPOL -p $APIM_PASS_INTERPOL -h $APIM_IPL_HOST -port 443 -c ../env/${OCP_NAMESPACE}/interpol/apis/api_InterpolInfoex.json
bash +x apim.sh api import -u $APIM_USERNAME_INTERPOL -p $APIM_PASS_INTERPOL -h $APIM_IPL_HOST -port 443 -c ../env/${OCP_NAMESPACE}/interpol/apis/api_ClearCache.json -a ../env/${OCP_NAMESPACE}/interpol/specs/ClearCache.json
bash +x apim.sh api import -u $APIM_USERNAME_INTERPOL -p $APIM_PASS_INTERPOL -h $APIM_IPL_HOST -port 443 -c ../env/${OCP_NAMESPACE}/interpol/apis/api_NicheHealthCheck.json -a ../env/${OCP_NAMESPACE}/interpol/specs/NicheHealthCheck.json
bash +x apim.sh app import -u $APIM_USERNAME_INTERPOL -p $APIM_PASS_INTERPOL -h $APIM_IPL_HOST -port 443 -c ../env/${OCP_NAMESPACE}/interpol/apps/application_NicheRMS.json
export NICHE_APP_ID=$(bash +x apim.sh app get -u $APIM_USERNAME_INTERPOL -p $APIM_PASS_INTERPOL -h $APIM_IPL_HOST -port 443 -n NicheApp | grep NicheApp | awk '{print $2}')
NICHE_APP_ID=$(echo $NICHE_APP_ID |awk '{print $3}')
response=$(curl -k -v -X POST --location "https://$APIM_IPL_HOST/api/portal/v1.4/applications/$NICHE_APP_ID/apikeys" --header "Content-Type: application/json" --header "Authorization: Basic YXBpYWRtaW46Y2hhbmdlbWU=" --data @data.json)
export NICHE_APP_IPL_API_KEY=$(echo $response | jq -r ".[0].id")
vault kv patch kv/${env}/apigateway/apimanager_interpol apikey_NicheApp=${NICHE_APP_IPL_API_KEY}
bash +x apim.sh app import -u $APIM_USERNAME_INTERPOL -p $APIM_PASS_INTERPOL -h $APIM_IPL_HOST -port 443 -c ../env/${OCP_NAMESPACE}/interpol/apps/application_SystemApp.json
export SYSTEM_APP_ID=$(bash +x apim.sh app get -u $APIM_USERNAME_INTERPOL -p $APIM_PASS_INTERPOL -h $APIM_IPL_HOST -port 443 -n SystemApp | grep SystemApp | awk '{print $2}')
SYSTEM_APP_ID=$(echo $SYSTEM_APP_ID |awk '{print $3}')
response=$(curl -k -v -X POST --location "https://$APIM_IPL_HOST/api/portal/v1.4/applications/$SYSTEM_APP_ID/apikeys" --header "Content-Type: application/json" --header "Authorization: Basic YXBpYWRtaW46Y2hhbmdlbWU=" --data @data.json)
export SYSTEM_APP_IPL_API_KEY=$(echo $response | jq -r ".[0].id")
vault kv patch kv/${env}/apigateway/apimanager_interpol apikey_SystemApp=${SYSTEM_APP_IPL_API_KEY}

else
  echo "API Keys already exist, hence bypassing the execution"
  
fi
