#!/bin/bash


ApiKey1=$(vault kv get --field=apikey_NicheApp kv/${env}/apigateway/apimanager_domestic | grep -E '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}')
ApiKey2=$(vault kv get --field=apikey_SystemApp kv/${env}/apigateway/apimanager_domestic | grep -E '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}')

if [ -z "$ApiKey1" ] && [ -z "$ApiKey2" ]; then

bash +x apim.sh settings import -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port 443 -c ../env/dri/domestic/settings/apimanager-dom-config.json
bash +x apim.sh app delete -n NicheApp -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_INTERPOL -h $APIM_DOM_HOST -port 443  -force
bash +x apim.sh app delete -n SystemApp -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port 443  -force
bash +x apim.sh api delete -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port 443 -force
bash +x apim.sh org delete -n AxwayAdmin -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port 443 -force
bash +x apim.sh org delete -n CaMS -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port 443 -force
bash +x apim.sh org delete -n NicheRMS -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port 443 -force
bash +x apim.sh settings import -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port 443 -c ../env/dri/domestic/settings/apimanager-dom-config.json
bash +x apim.sh org import -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port 443 -c ../env/dri/domestic/orgs/organization_AxwayAdmin.json
bash +x apim.sh org import -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port 443 -c ../env/dri/domestic/orgs/organization_CaMS.json
bash +x apim.sh org import -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port 443 -c ../env/dri/domestic/orgs/organization_NicheRMS.json
bash +x apim.sh api import -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port 443 -c ../env/dri/domestic/apis/api_Domesticemail.json
bash +x apim.sh api import -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port 443 -c ../env/dri/domestic/apis/api_ClearCache.json -a ../env/dri/domestic/specs/ClearCache.json
bash +x apim.sh api import -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port 443 -c ../env/dri/domestic/apis/api_NicheHealthCheck.json -a ../env/dri/domestic/specs/NicheHealthCheck.json
bash +x apim.sh app import -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port 443 -c ../env/dri/domestic/apps/application_NicheRMS.json
export NICHE_APP_ID=$(bash +x apim.sh app get -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port 443 -n NicheApp | grep NicheApp | awk '{print $2}')
NICHE_APP_ID=$(echo $NICHE_APP_ID |awk '{print $3}')

AUTH_HEADER="Authorization: Basic $(echo -n "${APIM_USERNAME_DOMESTIC}:${APIM_PASS_DOMESTIC}" | base64)"
response=$(curl -k -v -X POST --location "https://$APIM_DOM_HOST/api/portal/v1.4/applications/$NICHE_APP_ID/apikeys" --header "Content-Type: application/json" --header "$AUTH_HEADER" --data @data.json)
export NICHE_APP_DOM_API_KEY=$(echo $response | jq -r ".id")
vault kv patch kv/${env}/apigateway/apimanager_domestic apikey_NicheApp=${NICHE_APP_DOM_API_KEY}
bash +x apim.sh app import -u $APIM_USERNAME_DOMESTIC -p $APIM_PASS_DOMESTIC -h $APIM_DOM_HOST -port 443 -c ../env/dri/domestic/apps/application_SystemApp.json
export SYSTEM_APP_ID=$(bash +x apim.sh app get -u $APIM_USERNAME_INTERPOL -p $APIM_PASS_INTERPOL -h $APIM_DOM_HOST -port 443 -n SystemApp | grep SystemApp | awk '{print $2}')
SYSTEM_APP_ID=$(echo $SYSTEM_APP_ID |awk '{print $3}')
AUTH_HEADER="Authorization: Basic $(echo -n "${APIM_USERNAME_DOMESTIC}:${APIM_PASS_DOMESTIC}" | base64)"
response=$(curl -k -v -X POST --location "https://$APIM_DOM_HOST/api/portal/v1.4/applications/$SYSTEM_APP_ID/apikeys" --header "Content-Type: application/json" --header "$AUTH_HEADER" --data @data.json)
export SYSTEM_APP_DOM_API_KEY=$(echo $response | jq -r ".id")
vault kv patch kv/${env}/apigateway/apimanager_domestic apikey_SystemApp=${SYSTEM_APP_DOM_API_KEY}

else
  echo "API Keys already exist, hence bypassing the execution"

fi
