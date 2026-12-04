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



*** Keywords ***

Read_Json_Body
    [Documentation]             Reads json file from given path
    [Arguments]                 ${json_testdata_file_path}
    ${json_filePath}=           Catenate                    SEPARATOR=                  ${CURDIR}${json_testdata_file_path}
    ${json_file_Content}=       Get File                    ${json_filePath}
    ${json_file_Content_json}=                              Evaluate                    json.loads('''${json_file_content}''')    json
    RETURN                      ${json_file_Content_json}

*** Test Cases ***
TC01_Validate_get_singleuser_details_GET_Request
    [Documentation]             GET request to retrive single user data
    [Tags]                      APIAutomation
    &{headers}=                 Create Dictionary           API_Key=${api_key}

    #Sending GET request
    ${response}=                GET                         ${base_URL}/api/users/2
    Log                         ${response.json()}          WARN
    Log                         Status Code: ${response.status_code}                    WARN
    Status Should Be            200

    #Getting the Performance detail of the API
    Log                         ${response.elapsed}         WARN

    Should Be Equal As Strings                              ${response.json()}[_meta][message]                      ${get_singleuser_meta_msg}

    #Validating whether actual API response with Json test data

    ${json_filePath}=           Catenate                    SEPARATOR=                  ${CURDIR}/../../../data/API_data/Non_Salesforce/Get_SingleUser_Request.json
    ${json_file_Content}=       Get File                    ${json_filePath}
    ${json_file_Content_json}=                              Evaluate                    json.loads('''${json_file_content}''')    json

    Log                         ${json_file_Content_json}                               WARN
    Dictionaries Should Be Equal                            ${response.json()}[data]    ${json_file_Content_json}[data]

TC02_CreateUser_POST_Request
    [Documentation]             POST request to create an user data
    [Tags]                      APIAutomation

    #Reading Json request body file
    ${request_Body}=            Read_Json_Body              /../../../data/API_data/Non_Salesforce/Post_CreateUser_Request.json

    #Sending Post request
    ${response}=                POST                        ${base_URL}/api/users       json=${request_Body}

    #Validating the response
    Status Should Be            201
    Dictionary Should Contain Key                           ${response.json()}          createdAt
    Dictionary Should Contain Key                           ${response.json()}                 id

    #Removing keys from response dictioary , so that response matches with out expected json file
    ${response_json}=           Set Variable                ${response.json()}
    Remove From Dictionary      ${response_json}            id
    Remove From Dictionary      ${response_json}                 createdAt
    Remove From Dictionary      ${response_json}                 support
    Remove From Dictionary      ${response_json}                 _meta

    ${Expected_response}=            Read_Json_Body              /../../../data/API_data/Non_Salesforce/Post_CreateUser_Response.json

    Dictionaries Should Be Equal                        ${response_json}         ${Expected_response}               