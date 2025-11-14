#!/bin/bash 



# Retrieve API keys for NicheApp and SystemApp from Vault
ApiKey1=$(vault kv get --field=apikey_NicheApp kv/${env}/apigateway/apimanager_schengen | grep -E '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}')
ApiKey2=$(vault kv get --field=apikey_SystemApp kv/${env}/apigateway/apimanager_schengen | grep -E '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}')
ApiKey3=$(vault kv get --field=apikey_AAIMWebApp kv/${env}/apigateway/apimanager_schengen | grep -E '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}')

# Check if API keys are empty. If so, proceed with the following steps:
if [ -z "$ApiKey1" ] && [ -z "$ApiKey2" ] && [ -z "$ApiKey3" ] ; then
 


  # Import API Manager settings for Schengen environment
bash +x apim.sh settings import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -c ../env/dri/schengen/settings/apimanager-sgn-config.json
  # Delete NicheApp, SystemApp and AAIMWebApp applications from Schengen environment
  bash +x apim.sh app delete -n NicheApp -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443  -force
  bash +x apim.sh app delete -n SystemApp -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443  -force
  bash +x apim.sh app delete -n AAIMWebApp -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443  -force
  # Delete Existing APIs
  bash +x apim.sh api delete -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -force

  # Delete AxwayAdmin, CaMS and NicheRMS organizations from Schengen environment
  bash +x apim.sh org delete -n AxwayAdmin -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443  -force
  bash +x apim.sh org delete -n CaMS -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -force
  bash +x apim.sh org delete -n NicheRMS -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -force

  # Import AxwayAdmin, CaMS and NicheRMS organizations to Schengen environment
  bash +x apim.sh org import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -c ../env/dri/schengen/orgs/organization_AxwayAdmin.json
  bash +x apim.sh org import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -c ../env/dri/schengen/orgs/organization_CaMS.json
  bash +x apim.sh org import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -c ../env/dri/schengen/orgs/organization_NicheRMS.json

  # Import SchengenAlert, SchengenForm, AAIMToken, ClearCache and NicheHealthCheck APIs to Schengen environment
  bash +x apim.sh api import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -c ../env/dri/schengen/apis/api_SchengenAlert.json
  bash +x apim.sh api import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -c ../env/dri/schengen/apis/api_SchengenForm.json
  bash +x apim.sh api import -u $APIM_USERNAME_SCHENGEN  -p $APIM_PASS_SCHENGEN  -h $APIM_SGN_HOST -port 443 -c ../env/dri/schengen/apis/api_AAIMToken.json -a ../env/dri/schengen/specs/AAIMToken.yml
  bash +x apim.sh api import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -c ../env/dri/schengen/apis/api_ClearCache.json -a ../env/dri/schengen/specs/ClearCache.json
  bash +x apim.sh api import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -c ../env/dri/schengen/apis/api_NicheHealthCheck.json -a ../env/dri/schengen/specs/NicheHealthCheck.json

  # Import NicheRMS application to Schengen environment
  bash +x apim.sh app import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -c ../env/dri/schengen/apps/application_NicheRMS.json

  # Generate API key for NicheRMS application in Schengen environment
  export NICHE_APP_ID=$(bash +x apim.sh app get -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -n NicheApp | grep NicheApp | awk '{print $2}')

  NICHE_APP_ID=$(echo $NICHE_APP_ID |awk '{print $3}')

  AUTH_HEADER="Authorization: Basic $(echo -n "${APIM_USERNAME_SCHENGEN}:${APIM_PASS_SCHENGEN}" | base64)"
  curl -k -v -X POST --location "https://$APIM_SGN_HOST/api/portal/v1.4/applications/$NICHE_APP_ID/apikeys" --header "Content-Type: application/json" --header "$AUTH_HEADER" --data @data.json | tee output.json


  export NICHE_APP_SGN_API_KEY=$(cat output.json | jq -r ".id")

  # Store API key for NicheRMS application in Schengen environment in Vault
  vault kv patch kv/${env}/apigateway/apimanager_schengen apikey_NicheApp=${NICHE_APP_SGN_API_KEY}

  # Import SystemApp application to Schengen environment
  bash +x apim.sh app import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -c ../env/dri/schengen/apps/application_SystemApp.json

  # Generate API key for SystemApp application in Schengen environment
  export SYSTEM_APP_ID=$(bash +x apim.sh app get -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -n SystemApp | grep SystemApp | awk '{print $2}')
  SYSTEM_APP_ID=$(echo $SYSTEM_APP_ID |awk '{print $3}')
  
  AUTH_HEADER="Authorization: Basic $(echo -n "${APIM_USERNAME_SCHENGEN}:${APIM_PASS_SCHENGEN}" | base64)"

  response=$(curl -k -v -X POST --location "https://$APIM_SGN_HOST/api/portal/v1.4/applications/$SYSTEM_APP_ID/apikeys" --header "Content-Type: application/json" --header "$AUTH_HEADER" --data @data.json)
  export SYSTEM_APP_SGN_API_KEY=$(echo $response | jq -r ".id")

  # Store API key for SystemApp application in Schengen environment in Vault
  vault kv patch kv/${env}/apigateway/apimanager_schengen apikey_SystemApp=${SYSTEM_APP_SGN_API_KEY}

  # Import AAIMWebApp application to Schengen environment
  bash +x apim.sh app import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -c ../env/dri/schengen/apps/application_AAIMWebApp.json

  # Generate API key for AAIMWebApp application in Schengen environment
  export AAIM_APP_ID=$(bash +x apim.sh app get -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -n AAIMWebApp | grep AAIMWebApp | awk '{print $2}')
  AAIM_APP_ID=$(echo $AAIM_APP_ID |awk '{print $3}')
  
  AUTH_HEADER="Authorization: Basic $(echo -n "${APIM_USERNAME_SCHENGEN}:${APIM_PASS_SCHENGEN}" | base64)"
  response=$(curl -k -v -X POST --location "https://$APIM_SGN_HOST/api/portal/v1.4/applications/$AAIM_APP_ID/apikeys" --header "Content-Type: application/json" --header "$AUTH_HEADER" --data @data.json)
  export AAIM_APP_SGN_API_KEY=$(echo $response | jq -r ".id")

  # Store API key for AAIMWebApp application in Schengen environment in Vault
  vault kv patch kv/${env}/apigateway/apimanager_schengen apikey_AAIMWebApp=${AAIM_APP_SGN_API_KEY}

else
  echo "API Keys already exist, hence bypassing the execution"

fi
