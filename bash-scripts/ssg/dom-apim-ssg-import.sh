#!/bin/bash

# Set the port based on the environment variable
PORT=${APIM_DOM_PORT:-443}

# Import settings to the API Manager
bash +x apim.sh settings import -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port $PORT -c ../env/ssg/domestic/settings/apimanager-dom-config.json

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
bash +x apim.sh settings import -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port $PORT -c ../env/ssg/domestic/settings/apimanager-dom-config.json

# Re-import organizations
bash +x apim.sh org import -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port $PORT -c ../env/ssg/domestic/orgs/organization_AxwayAdmin.json
bash +x apim.sh org import -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port $PORT -c ../env/ssg/domestic/orgs/organization_CaMS.json
bash +x apim.sh org import -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port $PORT -c ../env/ssg/domestic/orgs/organization_NicheRMS.json

# Re-import APIs
bash +x apim.sh api import -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port $PORT -c ../env/ssg/domestic/apis/api_Domesticemail.json
bash +x apim.sh api import -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port $PORT -c ../env/ssg/domestic/apis/api_ClearCache.json -a ../env/ssg/domestic/specs/ClearCache.json
bash +x apim.sh api import -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port $PORT -c ../env/ssg/domestic/apis/api_NicheHealthCheck.json -a ../env/ssg/domestic/specs/NicheHealthCheck.json

# Re-import NicheRMS application
bash +x apim.sh app import -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port $PORT -c ../env/ssg/domestic/apps/application_NicheRMS.json

export NICHE_APP_ID=$(bash +x apim.sh app get -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port $PORT -n NicheApp | grep NicheApp | awk '{print $2}')
NICHE_APP_ID=$(echo $NICHE_APP_ID | awk '{print $3}')
echo "NICHE_APP_ID: $NICHE_APP_ID"

AUTH_HEADER="Authorization: Basic $(echo -n "${APIM_USERNAME_DOMESTIC}:${APIM_PASS_DOMESTIC}" | base64)"

response=$(curl -k -v -X GET --location "https://$APIM_DOM_HOST:$APIM_DOM_PORT/api/portal/v1.4/applications/$NICHE_APP_ID/apikeys" --header "Content-Type: application/json" --header "$AUTH_HEADER")
echo "response: $response"

export NICHE_APP_DOM_API_KEY=$(echo $response | jq -r '.[0].id')
echo "NICHE_API_KEY: $NICHE_APP_DOM_API_KEY"
echo $NICHE_APP_DOM_API_KEY
vault kv patch kv/${env}/apigateway/apimanager_domestic apikey_NicheApp=${NICHE_APP_DOM_API_KEY}

# Re-import SystemApp application
bash +x apim.sh app import -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port $PORT -c ../env/ssg/domestic/apps/application_SystemApp.json

# Re-import TestingApp application
bash +x apim.sh app import -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port $PORT -c ../env/ssg/domestic/apps/application_TestingApp.json