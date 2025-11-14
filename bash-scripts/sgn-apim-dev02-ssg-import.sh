#!/bin/bash

# Set the port based on the environment variable
PORT=${APIM_SGN_PORT:-443}

# Import API Manager settings for Schengen environment
bash +x apim.sh settings import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/schengen/settings/apimanager-sgn-config.json

# Delete existing applications
bash +x apim.sh app delete -n NicheApp -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port $PORT -force
bash +x apim.sh app delete -n SystemApp -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port $PORT -force
bash +x apim.sh app delete -n AAIMWebApp -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port $PORT -force
bash +x apim.sh app delete -n TestingApp -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port $PORT -force

# Delete existing APIs
bash +x apim.sh api delete -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port $PORT -force

# Delete AxwayAdmin, CaMS and NicheRMS organizations from Schengen environment
bash +x apim.sh org delete -n AxwayAdmin -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port $PORT -force
bash +x apim.sh org delete -n CaMS -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port $PORT -force
bash +x apim.sh org delete -n NicheRMS -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port $PORT -force

# Import AxwayAdmin, CaMS and NicheRMS organizations to Schengen environment
bash +x apim.sh org import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/schengen/orgs/organization_AxwayAdmin.json
bash +x apim.sh org import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/schengen/orgs/organization_CaMS.json
bash +x apim.sh org import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/schengen/orgs/organization_NicheRMS.json

# Import SchengenAlert, SchengenForm, AAIMToken, ClearCache and NicheHealthCheck APIs to Schengen environment
echo "DEBUG: Importing API from file: ../env/ssg-vm-dev02-axgw02/schengen/apis/api_SchengenAlert.json"

# Debug: Print first 50 lines of the JSON so CI logs don’t explode
head -200 ../env/ssg-vm-dev02-axgw02/schengen/apis/api_SchengenAlert.json

bash +x apim.sh api import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/schengen/apis/api_SchengenAlert.json
bash +x apim.sh api import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/schengen/apis/api_SchengenForm.json
bash +x apim.sh api import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/schengen/apis/api_AAIMToken.json -a ../env/ssg-vm-dev02-axgw02/schengen/specs/AAIMToken.yml
bash +x apim.sh api import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/schengen/apis/api_ClearCache.json -a ../env/ssg-vm-dev02-axgw02/schengen/specs/ClearCache.json
bash +x apim.sh api import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/schengen/apis/api_NicheHealthCheck.json -a ../env/ssg-vm-dev02-axgw02/schengen/specs/NicheHealthCheck.json

# Import NicheRMS application to Schengen environment
bash +x apim.sh app import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/schengen/apps/application_NicheRMS.json

export NICHE_APP_ID=$(bash +x apim.sh app get -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port $PORT -n NicheApp | grep NicheApp | awk '{print $2}')
NICHE_APP_ID=$(echo $NICHE_APP_ID | awk '{print $3}')
echo "NICHE_APP_ID: $NICHE_APP_ID"

AUTH_HEADER="Authorization: Basic $(echo -n "${APIM_USERNAME_SCHENGEN}:${APIM_PASS_SCHENGEN}" | base64)"

response=$(curl -k -v -X GET --location "https://$APIM_SGN_HOST:$APIM_SGN_PORT/api/portal/v1.4/applications/$NICHE_APP_ID/apikeys" --header "Content-Type: application/json" --header "$AUTH_HEADER")
echo "response: $response"

export NICHE_APP_SGN_API_KEY=$(echo $response | jq -r '.[0].id')
echo"NICHE_API_KEY: $NICHE_APP_SGN_API_KEY"
echo $NICHE_APP_SGN_API_KEY
vault kv patch kv/${env}/apigateway/apimanager_schengen apikey_NicheApp=${NICHE_APP_SGN_API_KEY}

# Import SystemApp application to Schengen environment
bash +x apim.sh app import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/schengen/apps/application_SystemApp.json

# Import AAIMWebApp application to Schengen environment
bash +x apim.sh app import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/schengen/apps/application_AAIMWebApp.json

export AAIM_APP_ID=$(bash +x apim.sh app get -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port $PORT -n AAIMWebApp | grep AAIMWebApp | awk '{print $2}')
AAIM_APP_ID=$(echo $AAIM_APP_ID | awk '{print $3}')
echo "AAIM_APP_ID: $AAIM_APP_ID"

AUTH_HEADER="Authorization: Basic $(echo -n "${APIM_USERNAME_SCHENGEN}:${APIM_PASS_SCHENGEN}" | base64)"

response=$(curl -k -v -X GET --location "https://$APIM_SGN_HOST:$APIM_SGN_PORT/api/portal/v1.4/applications/$AAIM_APP_ID/apikeys" --header "Content-Type: application/json" --header "$AUTH_HEADER")
echo "response: $response"

export AAIM_APP_SGN_API_KEY=$(echo $response | jq -r '.[0].id')
echo $AAIM_APP_SGN_API_KEY
vault kv patch kv/${env}/apigateway/apimanager_schengen apikey_AAIMWebApp=${AAIM_APP_SGN_API_KEY}

# Import TestingApp application to Schengen environment
bash +x apim.sh app import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/schengen/apps/application_TestingApp.json

echo "Schengen Import done"

# Set the port based on the environment variable
PORT=${APIM_IPL_PORT:-443}

# Import settings to the API Manager
bash +x apim.sh settings import -u $APIM_USERNAME_INTERPOL -p $APIM_PASS_INTERPOL -h $APIM_IPL_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/interpol/settings/apimanager-ipl-config.json

# Delete existing applications
bash +x apim.sh app delete -n NicheApp -u $APIM_USERNAME_INTERPOL -p $APIM_PASS_INTERPOL -h $APIM_IPL_HOST -port $PORT -force
bash +x apim.sh app delete -n SystemApp -u $APIM_USERNAME_INTERPOL -p $APIM_PASS_INTERPOL -h $APIM_IPL_HOST -port $PORT -force
bash +x apim.sh app delete -n TestingApp -u $APIM_USERNAME_INTERPOL -p $APIM_PASS_INTERPOL -h $APIM_IPL_HOST -port $PORT -force

# Delete existing APIs
bash +x apim.sh api delete -u $APIM_USERNAME_INTERPOL -p $APIM_PASS_INTERPOL -h $APIM_IPL_HOST -port $PORT -force

# Delete existing organizations
bash +x apim.sh org delete -n AxwayAdmin -u $APIM_USERNAME_INTERPOL -p $APIM_PASS_INTERPOL -h $APIM_IPL_HOST -port $PORT -force
bash +x apim.sh org delete -n CaMS -u $APIM_USERNAME_INTERPOL -p $APIM_PASS_INTERPOL -h $APIM_IPL_HOST -port $PORT -force
bash +x apim.sh org delete -n NicheRMS -u $APIM_USERNAME_INTERPOL -p $APIM_PASS_INTERPOL -h $APIM_IPL_HOST -port $PORT -force

# Re-import settings to the API Manager
bash +x apim.sh settings import -u $APIM_USERNAME_INTERPOL -p $APIM_PASS_INTERPOL -h $APIM_IPL_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/interpol/settings/apimanager-ipl-config.json

# Re-import organizations
bash +x apim.sh org import -u $APIM_USERNAME_INTERPOL -p $APIM_PASS_INTERPOL -h $APIM_IPL_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/interpol/orgs/organization_AxwayAdmin.json
bash +x apim.sh org import -u $APIM_USERNAME_INTERPOL -p $APIM_PASS_INTERPOL -h $APIM_IPL_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/interpol/orgs/organization_CaMS.json
bash +x apim.sh org import -u $APIM_USERNAME_INTERPOL -p $APIM_PASS_INTERPOL -h $APIM_IPL_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/interpol/orgs/organization_NicheRMS.json

# Re-import APIs
bash +x apim.sh api import -u $APIM_USERNAME_INTERPOL -p $APIM_PASS_INTERPOL -h $APIM_IPL_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/interpol/apis/api_InterpolAlert.json
bash +x apim.sh api import -u $APIM_USERNAME_INTERPOL -p $APIM_PASS_INTERPOL -h $APIM_IPL_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/interpol/apis/api_InterpolInfoex.json
bash +x apim.sh api import -u $APIM_USERNAME_INTERPOL -p $APIM_PASS_INTERPOL -h $APIM_IPL_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/interpol/apis/api_InterpolPersonAlert.json
bash +x apim.sh api import -u $APIM_USERNAME_INTERPOL -p $APIM_PASS_INTERPOL -h $APIM_IPL_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/interpol/apis/api_ClearCache.json -a ../env/ssg-vm-dev02-axgw02/interpol/specs/ClearCache.json
bash +x apim.sh api import -u $APIM_USERNAME_INTERPOL -p $APIM_PASS_INTERPOL -h $APIM_IPL_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/interpol/apis/api_NicheHealthCheck.json -a ../env/ssg-vm-dev02-axgw02/interpol/specs/NicheHealthCheck.json

# Re-import NicheRMS application
bash +x apim.sh app import -u $APIM_USERNAME_INTERPOL -p $APIM_PASS_INTERPOL -h $APIM_IPL_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/interpol/apps/application_NicheRMS.json

export NICHE_APP_ID=$(bash +x apim.sh app get -u $APIM_USERNAME_INTERPOL -p $APIM_PASS_INTERPOL -h $APIM_IPL_HOST -port $PORT -n NicheApp | grep NicheApp | awk '{print $2}')
NICHE_APP_ID=$(echo $NICHE_APP_ID | awk '{print $3}')
echo "NICHE_APP_ID: $NICHE_APP_ID"

AUTH_HEADER="Authorization: Basic $(echo -n "${APIM_USERNAME_INTERPOL}:${APIM_PASS_INTERPOL}" | base64)"

response=$(curl -k -v -X GET --location "https://$APIM_IPL_HOST:$APIM_IPL_PORT/api/portal/v1.4/applications/$NICHE_APP_ID/apikeys" --header "Content-Type: application/json" --header "$AUTH_HEADER")
echo "response: $response"

export NICHE_APP_IPL_API_KEY=$(echo $response | jq -r '.[0].id')
echo"NICHE_API_KEY: $NICHE_APP_IPL_API_KEY"
echo $NICHE_APP_IPL_API_KEY
vault kv patch kv/${env}/apigateway/apimanager_interpol apikey_NicheApp=${NICHE_APP_IPL_API_KEY}

# Re-import SystemApp application
bash +x apim.sh app import -u $APIM_USERNAME_INTERPOL -p $APIM_PASS_INTERPOL -h $APIM_IPL_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/interpol/apps/application_SystemApp.json

# Re-import TestingApp application
bash +x apim.sh app import -u $APIM_USERNAME_INTERPOL -p $APIM_PASS_INTERPOL -h $APIM_IPL_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/interpol/apps/application_TestingApp.json

echo "Interpol Import done"

# Set the port based on the environment variable
PORT=${APIM_EPL_PORT:-443}

# Import API Manager settings
bash +x apim.sh settings import -u $APIM_USERNAME_EUROPOL -p $APIM_PASS_EUROPOL -h $APIM_EPL_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/europol/settings/apimanager-epl-config.json

# Delete existing applications
bash +x apim.sh app delete -n NicheApp -u $APIM_USERNAME_EUROPOL -p $APIM_PASS_EUROPOL -h $APIM_EPL_HOST -port $PORT -force
bash +x apim.sh app delete -n SystemApp -u $APIM_USERNAME_EUROPOL -p $APIM_PASS_EUROPOL -h $APIM_EPL_HOST -port $PORT -force
bash +x apim.sh app delete -n TestingApp -u $APIM_USERNAME_EUROPOL -p $APIM_PASS_EUROPOL -h $APIM_EPL_HOST -port $PORT -force

# Delete existing APIs
bash +x apim.sh api delete -u $APIM_USERNAME_EUROPOL -p $APIM_PASS_EUROPOL -h $APIM_EPL_HOST -port $PORT -force

# Delete existing organizations
bash +x apim.sh org delete -n AxwayAdmin -u $APIM_USERNAME_EUROPOL -p $APIM_PASS_EUROPOL -h $APIM_EPL_HOST -port $PORT -force
bash +x apim.sh org delete -n CaMS -u $APIM_USERNAME_EUROPOL -p $APIM_PASS_EUROPOL -h $APIM_EPL_HOST -port $PORT -force
bash +x apim.sh org delete -n NicheRMS -u $APIM_USERNAME_EUROPOL -p $APIM_PASS_EUROPOL -h $APIM_EPL_HOST -port $PORT -force

# Import organizations
bash +x apim.sh org import -u $APIM_USERNAME_EUROPOL -p $APIM_PASS_EUROPOL -h $APIM_EPL_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/europol/orgs/organization_AxwayAdmin.json
bash +x apim.sh org import -u $APIM_USERNAME_EUROPOL -p $APIM_PASS_EUROPOL -h $APIM_EPL_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/europol/orgs/organization_CaMS.json
bash +x apim.sh org import -u $APIM_USERNAME_EUROPOL -p $APIM_PASS_EUROPOL -h $APIM_EPL_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/europol/orgs/organization_NicheRMS.json

# Import APIs
bash +x apim.sh api import -u $APIM_USERNAME_EUROPOL -p $APIM_PASS_EUROPOL -h $APIM_EPL_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/europol/apis/api_EuropolInfoEx.json
bash +x apim.sh api import -u $APIM_USERNAME_EUROPOL -p $APIM_PASS_EUROPOL -h $APIM_EPL_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/europol/apis/api_ClearCache.json -a ../env/ssg-vm-dev02-axgw02/europol/specs/ClearCache.json
bash +x apim.sh api import -u $APIM_USERNAME_EUROPOL -p $APIM_PASS_EUROPOL -h $APIM_EPL_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/europol/apis/api_NicheHealthCheck.json -a ../env/ssg-vm-dev02-axgw02/europol/specs/NicheHealthCheck.json

# Import applications
bash +x apim.sh app import -u $APIM_USERNAME_EUROPOL -p $APIM_PASS_EUROPOL -h $APIM_EPL_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/europol/apps/application_NicheRMS.json

export NICHE_APP_ID=$(bash +x apim.sh app get -u $APIM_USERNAME_EUROPOL -p $APIM_PASS_EUROPOL -h $APIM_EPL_HOST -port $PORT -n NicheApp | grep NicheApp | awk '{print $2}')
NICHE_APP_ID=$(echo $NICHE_APP_ID | awk '{print $3}')
echo "NICHE_APP_ID: $NICHE_APP_ID"

AUTH_HEADER="Authorization: Basic $(echo -n "${APIM_USERNAME_EUROPOL}:${APIM_PASS_EUROPOL}" | base64)"

response=$(curl -k -v -X GET --location "https://$APIM_EPL_HOST:$APIM_EPL_PORT/api/portal/v1.4/applications/$NICHE_APP_ID/apikeys" --header "Content-Type: application/json" --header "$AUTH_HEADER")
echo "response: $response"

export NICHE_APP_EPL_API_KEY=$(echo $response | jq -r '.[0].id')
echo"NICHE_API_KEY: $NICHE_APP_EPL_API_KEY"
echo $NICHE_APP_EPL_API_KEY
vault kv patch kv/${env}/apigateway/apimanager_europol apikey_NicheApp=${NICHE_APP_EPL_API_KEY}

bash +x apim.sh app import -u $APIM_USERNAME_EUROPOL -p $APIM_PASS_EUROPOL -h $APIM_EPL_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/europol/apps/application_SystemApp.json
bash +x apim.sh app import -u $APIM_USERNAME_EUROPOL -p $APIM_PASS_EUROPOL -h $APIM_EPL_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/europol/apps/application_TestingApp.json

echo "Europol Import done"

# Set the port based on the environment variable
PORT=${APIM_DOM_PORT:-443}

# Import settings to the API Manager
bash +x apim.sh settings import -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/domestic/settings/apimanager-dom-config.json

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
bash +x apim.sh settings import -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/domestic/settings/apimanager-dom-config.json

# Re-import organizations
bash +x apim.sh org import -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/domestic/orgs/organization_AxwayAdmin.json
bash +x apim.sh org import -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/domestic/orgs/organization_CaMS.json
bash +x apim.sh org import -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/domestic/orgs/organization_NicheRMS.json

# Re-import APIs
bash +x apim.sh api import -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/domestic/apis/api_Domesticemail.json
bash +x apim.sh api import -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/domestic/apis/api_ClearCache.json -a ../env/ssg-vm-dev02-axgw02/domestic/specs/ClearCache.json
bash +x apim.sh api import -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/domestic/apis/api_NicheHealthCheck.json -a ../env/ssg-vm-dev02-axgw02/domestic/specs/NicheHealthCheck.json

# Re-import NicheRMS application
bash +x apim.sh app import -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/domestic/apps/application_NicheRMS.json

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
bash +x apim.sh app import -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/domestic/apps/application_SystemApp.json

# Re-import TestingApp application
bash +x apim.sh app import -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port $PORT -c ../env/ssg-vm-dev02-axgw02/domestic/apps/application_TestingApp.json

echo "Domestic Import done"