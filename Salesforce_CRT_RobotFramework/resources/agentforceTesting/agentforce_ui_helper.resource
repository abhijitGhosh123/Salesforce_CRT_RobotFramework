*** Comments ***
Agentforce chat UI navigation custom keywords and helpers

*** Variables ***
${agent_icon}=                 //button[@aria-label\="Agentforce"]
${agentforce_window_title}=    //h2[@title\="Agentforce"]
${agentforce_input}=           Describe your task or ask a question
${chat_minimize}=              //button[@title\="Close"]
${disclaimer_text}=            about to use Agentforce
${disclaimer_button}           Got It
${pinned_text}                 Pin the Panel
${unpinned_text}               Unpin the Panel
${response_portion}            //div[@class\="slds-chat-message message-block message-block_inbound"]
${recommendations}             //div[@class\="rec-utterance"]//section//div[@class\="recommendation-card"]

# Agentforce chat navigation custom keywords
# ------------------------------------------
*** Keywords ***
    
Expand Agent Window
    [Documentation]    Expands the agent chat window unless it's already expanded
    ${expanded}=        IsElement        ${agentforce_window_title}
    IF                  ${expanded}
        Log To Console                Agent was already expanded    
    ELSE
        ClickElement                   ${agent_icon}     timeout=5
        VerifyElement                  ${agentforce_window_title}
        DismissNote                    # dismisses the "You are about to use Agentforce" note if needed
        VerifyInputElement             ${agentforce_input}
        Sleep           2              # wait few extra seconds for chat dialog to open first time
    END


DismissNote
    [Documentation]    Dismisses the "You are about to use Agentforce" note if needed
    ${note_displayed}=    IsText    ${disclaimer_text}    timeout=2
    IF                  ${note_displayed}
         ClickText       ${disclaimer_button}
    END    


Minimize Agent Window
    [Documentation]    Minimized the agent chat window unless it's already minimized
    # Note: you may need to modify variables in variables sect${msg_xpath}            ion according to your env
    ${expanded}=        IsElement        ${agentforce_window_title}
    Log To Console      ${expanded}
    IF                  ${expanded}
        ClickElement                     ${agent_icon}     5
    ELSE
        Log To Console                Agent was already minimized    
    END


Pin Agent Window
    [Documentation]    Pins or unpins the agent chat
    [Arguments]        ${pin}=True
    IF                 ${pin}
        ${pinned}=      IsNoText         ${unpinned_text}
        IF              ${pinned}
            ClickText       ${pinned_text}
            VerifyText      ${unpinned_text}
        ELSE
            Log To Console                Agent window was already pinned  
        END
    ELSE
        ${pinned}=      IsNoText         ${pinned_text}
        IF              ${pinned}
            ClickText       ${unpinned_text}
            VerifyText      ${pinned_text}
        ELSE
            Log To Console                Agent window was already unpinned   
        END        
    END


Close Agentforce Window
    [Documentation]    Closes the Agentforce Window
    ${window_open}=    IsElement    ${agentforce_window_title}
    IF                 ${window_open}
        ClickItem      Close        anchor=Agentforce    tag=button
    END


Open More information
    [Documentation]    Opens the Agentforce "More Information" dialog
    ${previous}=    SetConfig    ShadowDOM    on
    ClickItem       More Information          tag=button
    SetConfig    ShadowDOM                    ${previous}


Close More information
    [Documentation]    Closes the Agentforce "More Information" dialog
    ${previous}=    SetConfig    ShadowDOM    on
    ClickItem       close        tag=button 
    SetConfig    ShadowDOM       ${previous}


Send Prompt
    [Documentation]    Asks a question from Service agent and returns the reply. Makes sure chat window is expanded before typing.
    [Arguments]        ${prompt}    ${timeout}=60
    # Note: you may need to modify variables in variables section according to your env
    Expand Agent Window
    ${initial_index}=   Get Last Message Index
    Log To Console      ${initial_index}
    TypeText            ${agentforce_input}     ${prompt}\n    tag=input
    
    # Loop until reply is available or timeout reached
    FOR                ${i}     IN RANGE      ${timeout}
        ${current}=       Get Last Message Index
        Run Keyword If    ${current} >= ${initial_index} + 1    Exit FOR Loop
        IF                ${i} < ${timeout}
            Sleep    1
        ELSE
            Fail          Could not get reply from agent in ${timeout} seconds
        END
    END
    
    # Sleep for a bit to make sure streaming messages have time to be finalized
    Sleep                 5
    ${reply}=             GetText         (${response_portion})[${current}]//p/..    timeout=20
        
    RETURN              ${reply}

Get Last Message Index
    [Documentation]    Helper keyword to get last chat message index / count from a chat
    # Note: you may need to modify variables in variables section according to your env
    ${count}=          GetElementCount    ${response_portion}    timeout=2
    RETURN           ${count}


Get Last Response
    [Documentation]    Helper keyword to get last response as text
    # Note: you may need to modify variables in variables section according to your env
    ${last}=           Get Last Message Index
    ${response}=          GetText         (${response_portion})[${last}]//p
    RETURN             ${response}


Get Last Response Rich Text
    [Documentation]    Helper keyword to get the rich-text portion of last response, if any
    # Note: you may need to modify variables in variables section according to your env
    TRY    
        ${last}=           Get Last Message Index
        ${rich_text}=      GetText         (${response_portion})[${last}]//lightning-formatted-rich-text    timeout=5
    EXCEPT
        ${rich_text}=      Set Variable    ${EMPTY}  # Return empty if response has no rich-text portion
    END
    RETURN             ${rich_text}


Get Recommendation Count
    [Documentation]    Helper keyword to get recommendations in last response as text.
    ${count}=          GetElementCount         ${recommendations}
    RETURN             ${count}


Get Recommendation By Index
    [Documentation]    Helper keyword to get recommendation as text. We return each recommendation by index
    [Arguments]        ${index}=1
    ${recommendation}=          GetText         (${recommendations})[${index}]
    RETURN             ${recommendation}


Get Chat Record Field
    [Documentation]    Gets a record detail from agentforce response (by label).
    [Arguments]        ${label}    ${index}=1
    ${record_xpath_1}=  Set Variable  (//dt[@title\="${label}"])[${index}]/following-sibling::dd   
    ${record_xpath_2}=  Set Variable  (//span[@class\="test-id__field-label" and text()\="${label}"])[${index}]/ancestor::lightning-form-field//lightning-formatted-text
   
    TRY
         ${value}=          GetText        ${record_xpath_1} | ${record_xpath_2} 
    EXCEPT
        ${value}=           Set Variable    ${EMPTY}
    END
    RETURN             ${value}


Verify Chat Record Field
    [Documentation]    Verifies that agentforce response contains a record with a specific value under a label.
    [Arguments]        ${label}    ${expected}    ${index}=1
    TRY
        ${value}=    Get Chat Record Field    ${label}    ${index}
        Should Be Equal As Strings    ${value}    ${expected}
    EXCEPT
        Fail   Verification failed for label: ${label} at index ${index} with expected: ${expected}. The actual value was: ${value}                     
    END