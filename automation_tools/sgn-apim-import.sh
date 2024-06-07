#!/bin/bash     
export APIM_PASS_SCHENGEN=$(vault kv get kv/${ENV_NAME,,}/apigateway/apimanager_schengen | grep $APIM_USERNAME_SCHENGEN | awk '{print $2}')
export APIM_PASS_INTERPOL=$(vault kv get kv/${ENV_NAME,,}/apigateway/apimanager_interpol | grep $APIM_USERNAME_INTERPOL | awk '{print $2}')
export APIM_PASS_EUROPOL=$(vault kv get kv/${ENV_NAME,,}/apigateway/apimanager_europol | grep $APIM_USERNAME_EUROPOL | awk '{print $2}')    
export AXWAY_APIM_CLI_HOME=/builds/i-police-platform-build-projects/cams-configuration-import/automation_tools/apim-cli-1.13.7
echo $AXWAY_APIM_CLI_HOME
cd automation_tools/apim-cli-1.13.7/scripts
bash +x apim.sh settings import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -c ../env/${OCP_NAMESPACE}/schengen/settings/apimanager-sgn-config.json
bash +x apim.sh app delete -n NicheApp -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443  -force
bash +x apim.sh api delete -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -force
bash +x apim.sh app delete -n SystemApp -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443  -force
bash +x apim.sh org delete -n AxwayAdmin -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443  -force
bash +x apim.sh org delete -n CaMS -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -force
bash +x apim.sh org delete -n NicheRMS -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -force
bash +x apim.sh org import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -c ../env/${OCP_NAMESPACE}/schengen/orgs/organization_AxwayAdmin.json
bash +x apim.sh org import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -c ../env/${OCP_NAMESPACE}/schengen/orgs/organization_CaMS.json
bash +x apim.sh org import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -c ../env/${OCP_NAMESPACE}/schengen/orgs/organization_NicheRMS.json
bash +x apim.sh api import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -c ../env/${OCP_NAMESPACE}/schengen/apis/api_SchengenAlert.json
bash +x apim.sh api import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -c ../env/${OCP_NAMESPACE}/schengen/apis/api_SchengenForm.json
bash +x apim.sh api import -u $APIM_USERNAME_SCHENGEN  -p $APIM_PASS_SCHENGEN  -h $APIM_SGN_HOST -port 443 -c ../env/${OCP_NAMESPACE}/schengen/apis/api_AAIMToken.json -a ../env/${OCP_NAMESPACE}/schengen/specs/AAIMToken.yml
bash +x apim.sh api import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -c ../env/${OCP_NAMESPACE}/schengen/apis/api_ClearCache.json -a ../env/${OCP_NAMESPACE}/schengen/specs/ClearCache.json
bash +x apim.sh api import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -c ../env/${OCP_NAMESPACE}/schengen/apis/api_NicheHealthCheck.json -a ../env/${OCP_NAMESPACE}/schengen/specs/NicheHealthCheck.json
bash +x apim.sh app import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -c ../env/${OCP_NAMESPACE}/schengen/apps/application_NicheRMS.json
export NICHE_APP_ID=$(bash +x apim.sh app get -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -n NicheApp | grep NicheApp | awk '{print $2}')
curl -k -v -X POST --location "https://$APIM_SGN_HOST/api/portal/v1.4/applications/$NICHE_APP_ID/apikeys" --header "Content-Type: application/json" --header "Authorization: Basic YXBpYWRtaW46Y2hhbmdlbWU=" --data @data.json | tee output.json
export NICHE_APP_SGN_API_KEY=$(cat output.json | jq -r ".id")
vault kv patch kv/${ENV_NAME,,}/apigateway/apimanager_schengen apikey_NicheApp=${NICHE_APP_SGN_API_KEY}
bash +x apim.sh app import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -c ../env/${OCP_NAMESPACE}/schengen/apps/application_SystemApp.json
export SYSTEM_APP_ID=$(bash +x apim.sh app get -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -n SystemApp | grep SystemApp | awk '{print $2}')
curl -k -v -X POST --location "https://$APIM_SGN_HOST/api/portal/v1.4/applications/$SYSTEM_APP_ID/apikeys" --header "Content-Type: application/json" --header "Authorization: Basic YXBpYWRtaW46Y2hhbmdlbWU=" --data @data.json | tee output.json
export SYSTEM_APP_SGN_API_KEY=$(cat output.json | jq -r ".id")
vault kv patch kv/${ENV_NAME,,}/apigateway/apimanager_schengen apikey_SystemApp=${SYSTEM_APP_SGN_API_KEY}
bash +x apim.sh app import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -c ../env/${OCP_NAMESPACE}/schengen/apps/application_AAIMWebApp.json
export AAIM_APP_ID=$(bash +x apim.sh app get -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -n AAIMWebApp | grep AAIMWebApp | awk '{print $2}')
curl -k -v -X POST --location "https://$APIM_SGN_HOST/api/portal/v1.4/applications/$AAIM_APP_ID/apikeys" --header "Content-Type: application/json" --header "Authorization: Basic YXBpYWRtaW46Y2hhbmdlbWU=" --data @data.json | tee output.json
export AAIM_APP_SGN_API_KEY=$(cat output.json | jq -r ".id")
vault kv patch kv/${ENV_NAME,,}/apigateway/apimanager_schengen apikey_AAIMWebApp=${AAIM_APP_SGN_API_KEY}
