#!/bin/bash

# Set the port based on the environment variable
PORT=${APIM_DOM_PORT:-443}

# Import settings to the API Manager
bash +x apim.sh settings import -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port $PORT -c ../env/${OCP_NAMESPACE}/domestic/settings/apimanager-dom-config.json

# Delete existing applications
bash +x apim.sh app delete -n NicheApp -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port $PORT -force
bash +x apim.sh app delete -n SystemApp -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port $PORT -force
bash +x apim.sh app delete -n TestingApp -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port $PORT -force

# Delete existing APIs
bash +x apim.sh api delete -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port $PORT -force

# Delete existing organizations
bash +x apim.sh org delete -n AxwayAdmin -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port $PORT -force
bash +x apim.sh org delete -n CaMS -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port $PORT -force
bash +x apim.sh org delete -n NicheRMS -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port $PORT -force

# Re-import settings to the API Manager
bash +x apim.sh settings import -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port $PORT -c ../env/${OCP_NAMESPACE}/domestic/settings/apimanager-dom-config.json

# Re-import organizations
bash +x apim.sh org import -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port $PORT -c ../env/${OCP_NAMESPACE}/domestic/orgs/organization_AxwayAdmin.json
bash +x apim.sh org import -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port $PORT -c ../env/${OCP_NAMESPACE}/domestic/orgs/organization_CaMS.json
bash +x apim.sh org import -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port $PORT -c ../env/${OCP_NAMESPACE}/domestic/orgs/organization_NicheRMS.json

# Re-import APIs
bash +x apim.sh api import -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port $PORT -c ../env/${OCP_NAMESPACE}/domestic/apis/api_Domesticemail.json
bash +x apim.sh api import -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port $PORT -c ../env/${OCP_NAMESPACE}/domestic/apis/api_ClearCache.json -a ../env/${OCP_NAMESPACE}/domestic/specs/ClearCache.json
bash +x apim.sh api import -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port $PORT -c ../env/${OCP_NAMESPACE}/domestic/apis/api_NicheHealthCheck.json -a ../env/${OCP_NAMESPACE}/domestic/specs/NicheHealthCheck.json

# Re-import NicheRMS application
bash +x apim.sh app import -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port $PORT -c ../env/${OCP_NAMESPACE}/domestic/apps/application_NicheRMS.json

export NICHE_APP_ID=$(bash +x apim.sh app get -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port $PORT -n NicheApp | grep NicheApp | awk '{print $2}')
NICHE_APP_ID=$(echo $NICHE_APP_ID | awk '{print $3}')
echo "NICHE_APP_ID: $NICHE_APP_ID"

<<<<<<< HEAD
response=$(curl -k -v -X GET --location "https://$APIM_DOM_HOST/api/portal/v1.4/applications/$NICHE_APP_ID/apikeys" --header "Content-Type: application/json" --header "Authorization: Basic Y2dpYWRtaW46Y2hhbmdlbWU=")
echo "response: $response"

export NICHE_APP_IPL_API_KEY=$(echo $response | jq -r ".id")
echo $NICHE_APP_IPL_API_KEY
=======
#response=$(curl -k -v -X GET --location "https://$APIM_DOM_HOST/api/portal/v1.4/applications/$NICHE_APP_ID/apikeys" --header "Content-Type: application/json" --header "Authorization: Basic Y2dpYWRtaW46Y2hhbmdlbWU=")
#echo "response: $response"

#export NICHE_APP_DOM_API_KEY=$(echo $NICHE_APP_ID | jq -r ".id")
export NICHE_APP_DOM_API_KEY=$NICHE_APP_ID
echo $NICHE_APP_DOM_API_KEY
>>>>>>> feature/POLICE_BLM-12046_1
vault kv patch kv/${env}/apigateway/apimanager_domestic apikey_NicheApp=${NICHE_APP_DOM_API_KEY}

# Re-import SystemApp application
bash +x apim.sh app import -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port $PORT -c ../env/${OCP_NAMESPACE}/domestic/apps/application_SystemApp.json

# Re-import TestingApp application
bash +x apim.sh app import -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port $PORT -c ../env/${OCP_NAMESPACE}/domestic/apps/application_TestingApp.json