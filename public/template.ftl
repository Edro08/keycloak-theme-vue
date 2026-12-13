<#function j val="">
  <#return (val?string)?json_string?replace("</", "<\\/")>
</#function>
<#function jUrl val="">
  <#return (val?string)?replace("&amp;", "&")?json_string?replace("</", "<\\/")>
</#function>
<#macro registrationLayout bodyClass="" displayInfo=false displayMessage=true displayRequiredFields=false pageId="">
<#assign safeLoginAction = "">
<#if pageId != "error" && pageId != "info">
    <#attempt>
        <#if url?? && url.loginAction??>
            <#assign safeLoginAction = url.loginAction>
        </#if>
    <#recover>
        <#assign safeLoginAction = "">
    </#recover>
</#if>
<!DOCTYPE html>
<html lang="<#if locale?? && locale.currentLanguageTag??>${locale.currentLanguageTag}<#else>es</#if>">
<head>
    <meta charset="UTF-8">
    <title><#if realm?? && realm.name??>${realm.name}<#else>Keycloak</#if></title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="color-scheme" content="dark">
    <meta name="theme-color" content="#000000">

    <!-- Embedded Pixel-Art Favicon (Prevents 404 /favicon.ico requests) -->
    <link rel="icon" type="image/svg+xml" href="data:image/svg+xml,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 8 8' shape-rendering='crispEdges'><rect width='8' height='8' rx='2' fill='%230b0b0f'/><rect x='2' y='1' width='4' height='1' fill='%2393c5fd'/><rect x='2' y='2' width='1' height='2' fill='%2393c5fd'/><rect x='5' y='2' width='1' height='2' fill='%2393c5fd'/><rect x='1' y='4' width='6' height='3' fill='%233b82f6'/><rect x='3' y='5' width='2' height='1' fill='%23ffffff'/></svg>">

    <#if url?? && url.resourcesPath??>
        <link rel="stylesheet" href="${url.resourcesPath}/app.css">
    </#if>
</head>
<body>
    <div id="app"></div>

    <!-- Strict-CSP-safe JSON context (non-executable, removed from DOM on mount) -->
    <script id="kc-context" type="application/json">{
      "pageId": "${j(pageId)}",
      "locale": {
        "current": "<#if locale?? && locale.currentLanguageTag??>${j(locale.currentLanguageTag)}<#else>es</#if>",
        "currentLabel": "<#if locale?? && locale.current??>${j(locale.current)}<#else>Español</#if>",
        "supported": [
          <#if realm?? && realm.internationalizationEnabled?? && realm.internationalizationEnabled && locale?? && locale.supported??>
            <#list locale.supported as l>
              {
                "label": "${j(l.label)}",
                "languageTag": "<#if l.languageTag??>${j(l.languageTag)}</#if>",
                "url": "${jUrl(l.url)}"
              }<#sep>,
            </#list>
          </#if>
        ]
      },
      "realm_config": {
        "name": "<#if realm?? && realm.name??>${j(realm.name)}</#if>",
        "rememberMe": <#if realm?? && realm.rememberMe?? && realm.rememberMe>true<#else>false</#if>,
        "resetPasswordAllowed": <#if realm?? && realm.resetPasswordAllowed?? && realm.resetPasswordAllowed>true<#else>false</#if>,
        "loginWithEmailAllowed": <#if realm?? && realm.loginWithEmailAllowed?? && realm.loginWithEmailAllowed>true<#else>false</#if>,
        "registrationAllowed": <#if realm?? && realm.registrationAllowed?? && realm.registrationAllowed>true<#else>false</#if>,
        "registrationEmailAsUsername": <#if realm?? && realm.registrationEmailAsUsername?? && realm.registrationEmailAsUsername>true<#else>false</#if>,
        "duplicateEmailsAllowed": <#if realm?? && realm.duplicateEmailsAllowed?? && realm.duplicateEmailsAllowed>true<#else>false</#if>,
        "isAppInitiatedAction": <#if isAppInitiatedAction?? && isAppInitiatedAction>true<#else>false</#if>
      },
      "user": {
        "username": "<#if user?? && user.username??>${j(user.username)}<#elseif login?? && login.username??>${j(login.username)}</#if>",
        "firstName": "<#if user?? && user.firstName??>${j(user.firstName)}</#if>",
        "lastName": "<#if user?? && user.lastName??>${j(user.lastName)}</#if>",
        "email": "<#if user?? && user.email??>${j(user.email)}</#if>",
        "editUsernameAllowed": <#if user?? && user.editUsernameAllowed?? && user.editUsernameAllowed>true<#else>false</#if>
      },
      "register": {
        "firstName": "<#if register?? && register.formData?? && register.formData.firstName??>${j(register.formData.firstName)}</#if>",
        "lastName": "<#if register?? && register.formData?? && register.formData.lastName??>${j(register.formData.lastName)}</#if>",
        "email": "<#if register?? && register.formData?? && register.formData.email??>${j(register.formData.email)}</#if>",
        "username": "<#if register?? && register.formData?? && register.formData.username??>${j(register.formData.username)}</#if>"
      },
      "urls": {
        "loginAction": "<#if safeLoginAction != "">${jUrl(safeLoginAction)}</#if>",
        "loginResetCredentials": "<#if url?? && url.loginResetCredentialsUrl??>${jUrl(url.loginResetCredentialsUrl)}</#if>",
        "login": "<#if url?? && url.loginUrl??>${jUrl(url.loginUrl)}</#if>",
        "registrationAction": "<#if url?? && url.registrationAction??>${jUrl(url.registrationAction)}<#elseif safeLoginAction != "">${jUrl(safeLoginAction)}</#if>",
        "registration": "<#if url?? && url.registrationUrl??>${jUrl(url.registrationUrl)}</#if>",
        "resourcesPath": "<#if url?? && url.resourcesPath??>${jUrl(url.resourcesPath)}</#if>",
        "loginRestartFlowUrl": "<#if url?? && url.loginRestartFlowUrl??>${jUrl(url.loginRestartFlowUrl)}</#if>",
        "logoutConfirmAction": "<#if url?? && url.logoutConfirmAction??>${jUrl(url.logoutConfirmAction)}<#elseif safeLoginAction != "">${jUrl(safeLoginAction)}</#if>"
      },
      "message": {
        "type": "<#if message?? && message.type??>${j(message.type)}</#if>",
        "summary": "<#if message?? && message.summary??>${j(message.summary)}<#elseif messageHeader??><#attempt>${j(msg(messageHeader))}<#recover>${j(messageHeader)}</#recover></#if>",
        "header": "<#if messageHeader??><#attempt>${j(msg(messageHeader))}<#recover>${j(messageHeader)}</#recover></#if>",
        "error": "<#if message?? && message.summary?? && (!message.type?? || message.type == 'error')>${j(message.summary)}</#if>"
      },
      "skipLink": <#if skipLink?? && skipLink>true<#else>false</#if>,
      "actionUri": "<#if actionUri??>${jUrl(actionUri)}</#if>",
      "pageRedirectUri": "<#if pageRedirectUri??>${jUrl(pageRedirectUri)}</#if>",
      "requiredActions": [<#if requiredActions??><#list requiredActions as action>"${j(action)}"<#sep>, </#list></#if>],
      "termsText": "<#attempt><#if kcSanitize?? && msg("termsText")??>${j(kcSanitize(msg("termsText")))}</#if><#recover></#recover>",
      "termsTitle": "<#attempt><#if msg?? && msg("termsTitle")??>${j(msg("termsTitle"))}</#if><#recover></#recover>",
      "idpAlias": "<#attempt><#if brokerContext?? && brokerContext.idpConfig?? && brokerContext.idpConfig.alias??>${j(brokerContext.idpConfig.alias)}<#elseif idpAlias??>${j(idpAlias)}</#if><#recover></#recover>",
      "idpDisplayName": "<#attempt><#if brokerContext?? && brokerContext.idpConfig?? && brokerContext.idpConfig.displayName??>${j(brokerContext.idpConfig.displayName)}<#elseif idpDisplayName??>${j(idpDisplayName)}</#if><#recover></#recover>",
      "social": {
        "displayInfo": <#if displayInfo?? && displayInfo>true<#else>false</#if>,
        "providers": [
          <#if social?? && social.providers??>
            <#list social.providers as p>
              {
                "alias": "${j(p.alias)}",
                "displayName": "${j(p.displayName)}",
                "loginUrl": "${jUrl(p.loginUrl)}",
                "iconClasses": "${j(p.iconClasses!'')}"
              }<#sep>,
            </#list>
          </#if>
        ]
      },
      "authExecutions": [
        <#if auth?? && auth.authenticationSelections??>
          <#list auth.authenticationSelections as exec>
            {
              "authExecId": "${j(exec.authExecId)}",
              "displayName": "${j(exec.displayName)}",
              "helpText": "${j(exec.helpText!'')}",
              "iconCssClass": "${j(exec.iconCssClass!'')}"
            }<#sep>,
          </#list>
        </#if>
      ],
      "webauthn": {
        "challenge": "<#attempt><#if authenticators?? && authenticators.challenge??>${j(authenticators.challenge)}<#elseif challenge??>${j(challenge)}</#if><#recover></#recover>",
        "userId": "<#attempt><#if authenticators?? && authenticators.userId??>${j(authenticators.userId)}<#elseif userId??>${j(userId)}</#if><#recover></#recover>",
        "username": "<#attempt><#if authenticators?? && authenticators.username??>${j(authenticators.username)}<#elseif username??>${j(username)}</#if><#recover></#recover>",
        "signatureAlgorithms": [<#attempt><#if authenticators?? && authenticators.signatureAlgorithms??><#list authenticators.signatureAlgorithms as alg>"${j(alg)}"<#sep>, </#list></#if><#recover></#recover>],
        "rpEntityName": "<#attempt><#if authenticators?? && authenticators.rpEntityName??>${j(authenticators.rpEntityName)}</#if><#recover></#recover>",
        "rpId": "<#attempt><#if authenticators?? && authenticators.rpId??>${j(authenticators.rpId)}</#if><#recover></#recover>",
        "attestationConveyancePreference": "<#attempt><#if authenticators?? && authenticators.attestationConveyancePreference??>${j(authenticators.attestationConveyancePreference)}</#if><#recover></#recover>",
        "authenticatorAttachment": "<#attempt><#if authenticators?? && authenticators.authenticatorAttachment??>${j(authenticators.authenticatorAttachment)}</#if><#recover></#recover>",
        "requireResidentKey": "<#attempt><#if authenticators?? && authenticators.requireResidentKey??>${j(authenticators.requireResidentKey)}</#if><#recover></#recover>",
        "userVerificationRequirement": "<#attempt><#if authenticators?? && authenticators.userVerificationRequirement??>${j(authenticators.userVerificationRequirement)}</#if><#recover></#recover>",
        "createTimeout": <#attempt><#if authenticators?? && authenticators.createTimeout??>${authenticators.createTimeout?c}<#else>0</#if><#recover>0</#recover>,
        "isUserIdentified": <#attempt><#if isUserIdentified?? && isUserIdentified>true<#else>false</#if><#recover>false</#recover>
      },
      "totp": {
        "totpSecretQrCode": "<#if totp?? && totp.totpSecretQrCode??>${j(totp.totpSecretQrCode)}</#if>",
        "totpSecretEncoded": "<#if totp?? && totp.totpSecretEncoded??>${j(totp.totpSecretEncoded)}</#if>",
        "totpSecret": "<#if totp?? && totp.totpSecret??>${j(totp.totpSecret)}</#if>",
        "manualUrl": "<#if totp?? && totp.manualUrl??>${jUrl(totp.manualUrl)}</#if>",
        "qrUrl": "<#if totp?? && totp.qrUrl??>${jUrl(totp.qrUrl)}</#if>",
        "policyType": "<#if totp?? && totp.policy?? && totp.policy.type??>${j(totp.policy.type)}<#else>totp</#if>",
        "policyDigits": <#if totp?? && totp.policy?? && totp.policy.digits??>${totp.policy.digits?c}<#else>6</#if>,
        "policyPeriod": <#if totp?? && totp.policy?? && totp.policy.period??>${totp.policy.period?c}<#else>30</#if>
      },
      "mode": "<#if mode??>${j(mode)}</#if>",
      "otpLogin": {
        "selectedCredentialId": "<#if otpLogin?? && otpLogin.selectedCredentialId??>${j(otpLogin.selectedCredentialId)}</#if>",
        "userOtpCredentials": [
          <#if otpLogin?? && otpLogin.userOtpCredentials??>
            <#list otpLogin.userOtpCredentials as cred>
              {
                "id": "${j(cred.id)}",
                "userLabel": "${j(cred.userLabel)}"
              }<#sep>,
            </#list>
          </#if>
        ]
      },
      "oauth": {
        "code": "<#if oauth?? && oauth.code??>${j(oauth.code)}</#if>",
        "action": "<#if url?? && url.oauthAction??>${jUrl(url.oauthAction)}</#if>",
        "clientScopesRequested": [
          <#if oauth?? && oauth.clientScopesRequested??>
            <#list oauth.clientScopesRequested as clientScope>
              {
                "consentScreenText": "<#if clientScope.consentScreenText??>${j(kcSanitize(advancedMsg(clientScope.consentScreenText)))}</#if>",
                "parameterizedScopeParameter": "<#if clientScope.parameterizedScopeParameter??>${j(clientScope.parameterizedScopeParameter)}</#if>"
              }<#sep>,
            </#list>
          </#if>
        ]
      },
      "client": {
        "baseUrl": "<#if client?? && client.baseUrl??>${jUrl(client.baseUrl)}</#if>",
        "clientId": "<#if client?? && client.clientId??>${j(client.clientId)}</#if>",
        "name": "<#if client?? && client.name?has_content>${j(kcSanitize(advancedMsg(client.name)))}<#elseif client?? && client.clientId??>${j(client.clientId)}</#if>",
        "logoUri": "<#if client?? && client.attributes?? && client.attributes.logoUri??>${jUrl(client.attributes.logoUri)}</#if>",
        "tosUri": "<#if client?? && client.attributes?? && client.attributes.tosUri??>${jUrl(client.attributes.tosUri)}</#if>",
        "policyUri": "<#if client?? && client.attributes?? && client.attributes.policyUri??>${jUrl(client.attributes.policyUri)}</#if>"
      },
      "recoveryCodesConfig": {
        "generatedRecoveryAuthnCodesList": [
          <#if recoveryAuthnCodesConfigBean?? && recoveryAuthnCodesConfigBean.generatedRecoveryAuthnCodesList??>
            <#list recoveryAuthnCodesConfigBean.generatedRecoveryAuthnCodesList as code>
              "${j(code)}"<#sep>,
            </#list>
          </#if>
        ],
        "generatedRecoveryAuthnCodesAsString": "<#if recoveryAuthnCodesConfigBean?? && recoveryAuthnCodesConfigBean.generatedRecoveryAuthnCodesAsString??>${j(recoveryAuthnCodesConfigBean.generatedRecoveryAuthnCodesAsString)}</#if>",
        "generatedAt": "<#if recoveryAuthnCodesConfigBean?? && recoveryAuthnCodesConfigBean.generatedAt??>${recoveryAuthnCodesConfigBean.generatedAt?c}</#if>"
      },
      "device": {
        "verificationAction": "<#if url?? && url.oauth2DeviceVerificationAction??>${jUrl(url.oauth2DeviceVerificationAction)}</#if>",
        "userCode": "<#if deviceVerification?? && deviceVerification.userCode??>${j(deviceVerification.userCode)}</#if>"
      },
      "triggered_from_aia": <#if triggered_from_aia?? && triggered_from_aia>true<#else>false</#if>
    }</script>

    <#if url?? && url.resourcesPath??>
        <script type="module" src="${url.resourcesPath}/env.js"></script>
        <script type="module" src="${url.resourcesPath}/app.js"></script>
    </#if>
</body>
</html>
</#macro>

<#macro layout pageId="">
    <@registrationLayout pageId=pageId><#nested></@registrationLayout>
</#macro>
