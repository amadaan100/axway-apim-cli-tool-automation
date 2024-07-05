#!/bin/bash


if [[ ${ENV_NAME} == 'DRI_DEV' ]] || [[ ${ENV_NAME} == 'DRI_TST' ]] || [[ ${ENV_NAME} == 'DRI_ACC' ]] || [[ ${ENV_NAME} == 'DRI_PRD' ]]; then
    export env=${ENV_NAME};
else
    export env=${ENV_NAME,,};
fi

  export APIM_PASS_SCHENGEN=$(vault kv get kv/${env}/apigateway/apimanager_schengen | grep $APIM_USERNAME_SCHENGEN | awk '{print $2}')
  export APIM_PASS_INTERPOL=$(vault kv get kv/${env}/apigateway/apimanager_interpol | grep $APIM_USERNAME_INTERPOL | awk '{print $2}')
  export APIM_PASS_EUROPOL=$(vault kv get kv/${env}/apigateway/apimanager_europol | grep $APIM_USERNAME_EUROPOL | awk '{print $2}') 

# Import API Manager settings
bash +x apim.sh settings import -u $APIM_USERNAME_EUROPOL -p $APIM_PASS_EUROPOL -h $APIM_EPL_HOST -port 443 -c ../env/${OCP_NAMESPACE}/europol/settings/apimanager-epl-config.json

# Get API keys from Vault
ApiKey1=$(vault kv get --field=apikey_NicheApp kv/${env}/apigateway/apimanager_europol | grep -vE '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}')
ApiKey2=$(vault kv get --field=apikey_SystemApp kv/${env}/apigateway/apimanager_europol | grep -vE '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}')

# Check if API keys are empty
if [ -z "$ApiKey1" ] && [ -z "$ApiKey2" ]; then

  # Delete existing applications and APIs
  bash +x apim.sh app delete -n NicheApp -u $APIM_USERNAME_EUROPOL -p $APIM_PASS_EUROPOL -h $APIM_EPL_HOST -port 443 -force
  bash +x apim.sh app delete -n SystemApp -u $APIM_USERNAME_EUROPOL -p $APIM_PASS_EUROPOL -h $APIM_EPL_HOST -port 443 -force
  bash +x apim.sh api delete -u $APIM_USERNAME_EUROPOL -p $APIM_PASS_EUROPOL -h $APIM_EPL_HOST -port 443 -force

  # Delete existing organizations
  bash +x apim.sh org delete -n AxwayAdmin -u $APIM_USERNAME_EUROPOL -p $APIM_PASS_EUROPOL -h $APIM_EPL_HOST -port 443 -force
  bash +x apim.sh org delete -n CaMS -u $APIM_USERNAME_EUROPOL -p $APIM_PASS_EUROPOL -h $APIM_EPL_HOST -port 443 -force
  bash +x apim.sh org delete -n NicheRMS -u $APIM_USERNAME_EUROPOL -p $APIM_PASS_EUROPOL -h $APIM_EPL_HOST -port 443 -force

  # Import organizations
  bash +x apim.sh org import -u $APIM_USERNAME_EUROPOL -p $APIM_PASS_EUROPOL -h $APIM_EPL_HOST -port 443 -c ../env/${OCP_NAMESPACE}/europol/orgs/organization_AxwayAdmin.json
  bash +x apim.sh org import -u $APIM_USERNAME_EUROPOL -p $APIM_PASS_EUROPOL -h $APIM_EPL_HOST -port 443 -c ../env/${OCP_NAMESPACE}/europol/orgs/organization_CaMS.json
  bash +x apim.sh org import -u $APIM_USERNAME_EUROPOL -p $APIM_PASS_EUROPOL -h $APIM_EPL_HOST -port 443 -c ../env/${OCP_NAMESPACE}/europol/orgs/organization_NicheRMS.json

  # Import APIs
  bash +x apim.sh api import -u $APIM_USERNAME_EUROPOL -p $APIM_PASS_EUROPOL -h $APIM_EPL_HOST -port 443 -c ../env/${OCP_NAMESPACE}/europol/apis/api_EuropolInfoEx.json
  bash +x apim.sh api import -u $APIM_USERNAME_EUROPOL -p $APIM_PASS_EUROPOL -h $APIM_EPL_HOST -port 443 -c ../env/${OCP_NAMESPACE}/europol/apis/api_ClearCache.json -a ../env/${OCP_NAMESPACE}/europol/specs/ClearCache.json
  bash +x apim.sh api import -u $APIM_USERNAME_EUROPOL -p $APIM_PASS_EUROPOL -h $APIM_EPL_HOST -port 443 -c ../env/${OCP_NAMESPACE}/europol/apis/api_NicheHealthCheck.json -a ../env/${OCP_NAMESPACE}/europol/specs/NicheHealthCheck.json

  # Import applications
  bash +x apim.sh app import -u $APIM_USERNAME_EUROPOL -p $APIM_PASS_EUROPOL -h $APIM_EPL_HOST -port 443 -c ../env/${OCP_NAMESPACE}/europol/apps/application_NicheRMS.json
  export NICHE_APP_ID=$(bash +x apim.sh app get -u $APIM_USERNAME_EUROPOL -p $APIM_PASS_EUROPOL -h $APIM_EPL_HOST -port 443 -n NicheApp | grep NicheApp | awk '{print $2}')
  NICHE_APP_ID=$(echo $NICHE_APP_ID |awk '{print $3}')
  echo $NICHE_APP_ID
  echo "https://$APIM_EPL_HOST/api/portal/v1.4/applications/$NICHE_APP_ID/apikeys"
  response=$(curl -k -v -X POST --location "https://$APIM_EPL_HOST/api/portal/v1.4/applications/$NICHE_APP_ID/apikeys" --header "Content-Type: application/json" --header "Authorization: Basic YXBpYWRtaW46Y2hhbmdlbWU=" --data @data.json)
  export NICHE_APP_EPL_API_KEY=$(echo $response  | jq -r ".[0].id")
  vault kv patch kv/${env}/apigateway/apimanager_europol apikey_NicheApp=${NICHE_APP_EPL_API_KEY}

  bash +x apim.sh app import -u $APIM_USERNAME_EUROPOL -p $APIM_PASS_EUROPOL -h $APIM_EPL_HOST -port 443 -c ../env/${OCP_NAMESPACE}/europol/apps/application_SystemApp.json
  export SYSTEM_APP_ID=$(bash +x apim.sh app get -u $APIM_USERNAME_EUROPOL -p $APIM_PASS_EUROPOL -h $APIM_EPL_HOST -port 443 -n SystemApp | grep SystemApp | awk '{print $2}')
  SYSTEM_APP_ID=$(echo $SYSTEM_APP_ID |awk '{print $3}')
  response=$(curl -k -v -X POST --location "https://$APIM_EPL_HOST/api/portal/v1.4/applications/$SYSTEM_APP_ID/apikeys" --header "Content-Type: application/json" --header "Authorization: Basic YXBpYWRtaW46Y2hhbmdlbWU=" --data @data.json)
  export SYSTEM_APP_EPL_API_KEY=$(echo $response | jq -r ".[0].id")
  vault kv patch kv/${env}/apigateway/apimanager_europol apikey_SystemApp=${SYSTEM_APP_EPL_API_KEY}

else
  echo "API Keys already exist, hence bypassing the execution"
  
fi
