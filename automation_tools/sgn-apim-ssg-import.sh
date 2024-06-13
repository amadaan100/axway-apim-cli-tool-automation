
#!/bin/bash

  # Import API Manager settings for Schengen environment
  bash +x apim.sh settings import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -c ../env/apigateway-dev01/schengen/settings/apimanager-sgn-config.json
  sleep 36000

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

  # Import SystemApp application to Schengen environment
  bash +x apim.sh app import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -c ../env/${OCP_NAMESPACE}/schengen/apps/application_SystemApp.json

  # Import AAIMWebApp application to Schengen environment
  bash +x apim.sh app import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -c ../env/${OCP_NAMESPACE}/schengen/apps/application_AAIMWebApp.json

  # Import TestingApp application to Schengen environment
  bash +x apim.sh app import -u $APIM_USERNAME_SCHENGEN -p $APIM_PASS_SCHENGEN -h $APIM_SGN_HOST -port 443 -c ../env/${OCP_NAMESPACE}/schengen/apps/application_TestingApp.json
