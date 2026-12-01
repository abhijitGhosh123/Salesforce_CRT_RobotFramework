*** Settings ***
Library    RequestsLibrary
Library    JSONLibrary
Library    JsonValidator
Library    JSONSchemaLibrary
Library    XML

# Suite Setup
# Suite Teardown    

*** Variables ***
${base_URL}    https://reqres.in
${api_key}     free_user_349aROkgnhg7JAIL1cPkXO0NILg

*** Keywords ***
Create a Session 


*** Test Cases ***
TC01_Validate_get_singleuser_details
    ${response}= GET    ${base_}

