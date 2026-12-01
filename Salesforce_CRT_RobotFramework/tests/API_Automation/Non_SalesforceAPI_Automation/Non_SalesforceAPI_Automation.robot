*** Settings ***
Library                RequestsLibrary
Library                JSONLibrary
Library                JsonValidator
Library                JSONSchemaLibrary
Library                XML
Library                Collections

# Suite Setup
# Suite Teardown

*** Variables ***
${base_URL}            https://reqres.in           #Hardcoded and exposed for now (WIP)
${api_key}             free_user_349aROkgnhg7JAIL1cPkXO0NILg

*** Keywords ***
Create a Session 


*** Test Cases ***
TC01_Validate_get_singleuser_details
    [Documentation]    GET request to retrive single user data
    [Tags]             APIAutomation
    &{headers}=        Create Dictionary           API_Key=${api_key}
    ${response}=       GET                         ${base_URL}/api/users/2
    Log                ${response.json()}          WARN
    Log                Status Code: ${response.status_code}    WARN
    Status Should Be                        200
    