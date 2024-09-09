#!/bin/bash


  # Import API Manager settings for Schengen environment
  bash +x apim.sh settings import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -c ../env/${OCP_NAMESPACE}/schengen/settings/apimanager-sgn-config.json

  # Delete existing applications
  bash +x apim.sh app delete -n NicheApp -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443  -force
  bash +x apim.sh app delete -n SystemApp -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443  -force
  bash +x apim.sh app delete -n AAIMWebApp -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443  -force
  bash +x apim.sh app delete -n TestingApp -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443  -force

  # Delete existing APIs
  bash +x apim.sh api delete -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -force
  # Delete AxwayAdmin, CaMS and NicheRMS organizations from Schengen environment
  bash +x apim.sh org delete -n AxwayAdmin -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443  -force
  bash +x apim.sh org delete -n CaMS -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -force
  bash +x apim.sh org delete -n NicheRMS -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -force

  # Import AxwayAdmin, CaMS and NicheRMS organizations to Schengen environment
  bash +x apim.sh org import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -c ../env/${OCP_NAMESPACE}/schengen/orgs/organization_AxwayAdmin.json
  bash +x apim.sh org import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -c ../env/${OCP_NAMESPACE}/schengen/orgs/organization_CaMS.json
  bash +x apim.sh org import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -c ../env/${OCP_NAMESPACE}/schengen/orgs/organization_NicheRMS.json

  # Import SchengenAlert, SchengenForm, AAIMToken, ClearCache and NicheHealthCheck APIs to Schengen environment
  bash +x apim.sh api import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -c ../env/${OCP_NAMESPACE}/schengen/apis/api_SchengenAlert.json
  bash +x apim.sh api import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -c ../env/${OCP_NAMESPACE}/schengen/apis/api_SchengenForm.json
  bash +x apim.sh api import -u $APIM_USERNAME_SCHENGEN  -p $APIM_PASS_SCHENGEN  -h $APIM_SGN_HOST -port 443 -c ../env/${OCP_NAMESPACE}/schengen/apis/api_AAIMToken.json -a ../env/${OCP_NAMESPACE}/schengen/specs/AAIMToken.yml
  bash +x apim.sh api import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -c ../env/${OCP_NAMESPACE}/schengen/apis/api_ClearCache.json -a ../env/${OCP_NAMESPACE}/schengen/specs/ClearCache.json
  bash +x apim.sh api import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -c ../env/${OCP_NAMESPACE}/schengen/apis/api_NicheHealthCheck.json -a ../env/${OCP_NAMESPACE}/schengen/specs/NicheHealthCheck.json

  # Import NicheRMS application to Schengen environment
  bash +x apim.sh app import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -c ../env/${OCP_NAMESPACE}/schengen/apps/application_NicheRMS.json


  export NICHE_APP_ID=$(bash +x apim.sh app get -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -n NicheApp | grep NicheApp | awk '{print $2}')

  NICHE_APP_ID=$(echo $NICHE_APP_ID |awk '{print $3}')

  echo "NICHE_APP_ID: $NICHE_APP_ID"

  response=$(curl -k -v -X GET --location "https://$APIM_SGN_HOST/api/portal/v1.4/applications/$NICHE_APP_ID/apikeys" --header "Content-Type: application/json" --header "Authorization: Basic Y2dpYWRtaW46Y2hhbmdlbWU=")

  echo "response: $response"

  export NICHE_APP_SGN_API_KEY=$(echo $response | jq -r ".id")

  echo $NICHE_APP_SGN_API_KEY

  vault kv patch kv/${env}/apigateway/apimanager_schengen apikey_NicheApp=${NICHE_APP_SGN_API_KEY}

  # Import SystemApp application to Schengen environment
  bash +x apim.sh app import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -c ../env/${OCP_NAMESPACE}/schengen/apps/application_SystemApp.json

  # Import AAIMWebApp application to Schengen environment
  bash +x apim.sh app import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -c ../env/${OCP_NAMESPACE}/schengen/apps/application_AAIMWebApp.json
  
  export AAIM_APP_ID=$(bash +x apim.sh app get -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -n AAIMWebApp | grep AAIMWebApp | awk '{print $2}')
 
  AAIM_APP_ID=$(echo $AAIM_APP_ID |awk '{print $3}')
  echo "AAIM_APP_ID: $AAIM_APP_ID"
  response=$(curl -k -v -X GET --location "https://$APIM_SGN_HOST/api/portal/v1.4/applications/$AAIM_APP_ID/apikeys" --header "Content-Type: application/json" --header "Authorization: Basic Y2dpYWRtaW46Y2hhbmdlbWU=")
  echo "response: $response"
  export AAIM_APP_SGN_API_KEY=$(echo $response | jq -r ".[0].id")
  echo $AAIM_APP_SGN_API_KEY
  vault kv patch kv/${env}/apigateway/apimanager_schengen apikey_AAIMWebApp=${AAIM_APP_SGN_API_KEY}

  export AAIM_APP_ID=$(bash +x apim.sh app get -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -n AAIMWebApp | grep AAIMWebApp | awk '{print $2}')

  AAIM_APP_ID=$(echo $AAIM_APP_ID |awk '{print $3}')
  echo "AAIM_APP_ID: $AAIM_APP_ID"
  response=$(curl -k -v -X GET --location "https://$APIM_SGN_HOST/api/portal/v1.4/applications/$AAIM_APP_ID/apikeys" --header "Content-Type: application/json" --header "Authorization: Basic Y2dpYWRtaW46Y2hhbmdlbWU=")
  echo "response: $response"
  export AAIM_APP_SGN_API_KEY=$(echo $response | jq -r ".id")
  echo $AAIM_APP_SGN_API_KEY
  vault kv patch kv/${env}/apigateway/apimanager_schengen apikey_AAIMWebApp=${AAIM_APP_SGN_API_KEY}

  # Import TestingApp application to Schengen environment
  bash +x apim.sh app import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -c ../env/${OCP_NAMESPACE}/schengen/apps/application_TestingApp.json
