*** Settings ***
Library                         RequestsLibrary
Library                         OperatingSystem
Library                         JSONLibrary
Library                         JsonValidator
Library                         JSONSchemaLibrary
Library                         XML
Library                         Collections


# Suite Setup
# Suite Teardown

*** Variables ***
${base_URL}                     https://reqres.in           
${api_key}                      free_user_349aROkgnhg7JAIL1cPkXO0NILg #Hardcoded and exposed for now (WIP)
${get_singleuser_meta_msg}      You are on the shared demo (no personal key), which has a low daily limit. A free account gives you your own key with 250 requests a day, plus request logs and your own collections.


*** Test Cases ***
TC01_Validate_get_singleuser_details
    [Documentation]             GET request to retrive single user data
    [Tags]                      APIAutomation
    &{headers}=                 Create Dictionary           API_Key=${api_key}
    ${response}=                GET                         ${base_URL}/api/users/2
    Log                         ${response.json()}          WARN
    Log                         Status Code: ${response.status_code}                    WARN
    Status Should Be            200

    #Getting the Performance detail of the API
    Log                         ${response.elapsed}         WARN

    Should Be Equal As Strings                              ${response.json()}[_meta][message]    ${get_singleuser_meta_msg}
    
    #Validating whether actual API response with Json test data 
    
    ${json_filePath}=          Catenate                        SEPERATOR=        ${EXECDIR}/data/API_data/Non_Salesforce/SingleUser.json        
