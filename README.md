# CaMS Configuration Import

## Description
The pipeline configured on this branch is responsible for automating jobs as mentioned below:
### KPS Entries Insertion
   This job is responsible for performing insertion of JSON entries in API Gateway KPS which would be prompted upon execution of python script. These entries are further leveraged into execution of policy flows responsible for integrating client with backend services.
### APIM CLI Config Import
   This job is responsible for importing configuration of API Manager without having to manually login into web console of API Manager. 

## How to trigger the jobs?

## Step 1
   Navigate to pipelines section under build on left hand side. You'll be redirected to a wep page displaying the pipelines along with their status

![step1](images/step1.png)
## Step 2
   At the top right corner of the web page, look for Run pipeline option which would further redirect you to a web page prompting you to select the branch you want to trigger the pipeline for. Select the main branch and the pipeline is built in such a manner that its jobs will be run for diiferent environments based upon the runtime variable fed by the user which is RUN_JOB in our case. The environments under the scope of this pipeline are ssg-dev,ssg-dev01,dri-dev and dri-tst. Just provide the value of RUN_JOB as any of the environments aforementioned on which you want pipeline to run and once you're done with that just click on Run pipeline option at the bottom left. Please refer to below screenshots:

![step2_1](images/step2_1.png)

![step2_2](images/step2_2.png)

## Step 3
   Jobs will be triggered as shown in the screenshot below on the environment fed by user as runtime variable

![step3](images/step3.png)


