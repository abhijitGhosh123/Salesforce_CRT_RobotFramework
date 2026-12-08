# Salesforce CRT Robot Framework

An automation portfolio project for testing Salesforce workflows and API integrations with Robot Framework and Copado Robotic Testing (CRT).

## Overview

The repository brings together browser-based Salesforce scenarios, API examples, reusable Robot Framework resources, and an early-stage Python Salesforce client. It demonstrates reusable keywords, generated test data, record validation, and test reporting.

## What’s included

- **Salesforce UI automation** — sample flows for creating and validating accounts, contacts, leads, and opportunities.
- **Salesforce authentication examples** — UI login and JWT / External Client App examples intended for configured Salesforce environments.
- **API automation examples** — ReqRes REST request and response checks, plus a SOAP test-suite scaffold.
- **Reusable resources** — shared login, browser setup, and Salesforce record keywords.
- **Org Intelligence Layer scaffold** — initial Python configuration and client files for Salesforce connectivity.
- **Test artifacts and data** — JSON/XML request data and sample Robot Framework output reports.

## Technology

- Python
- Robot Framework
- Copado Robotic Testing libraries, including QForce and QWeb
- Requests and RESTinstance for API examples
- FakerLibrary for generated test data

The Python dependencies listed in [`requirements.txt`](requirements.txt) do not install Copado CRT's licensed libraries. Install and configure those separately in the environment where the UI suites will run.

## Repository layout

```text
data/                   JSON/XML test data
libraries/
  Org_IntelligenceLayer/ Python Salesforce client scaffold and configuration
  Exploring_ExternalLibraries/
resources/              Shared Robot Framework resources and keywords
tests/
  API_Automation/        Salesforce and non-Salesforce API examples
  Org_IntelligenceLayer_Tests/
                          Salesforce client connection test
  *.robot               Salesforce UI flows and environment check
requirements.txt         Python dependency list
```

## Prerequisites

- Python 3
- Robot Framework and the Python packages in `requirements.txt`
- Copado Robotic Testing libraries and a supported browser setup to run UI suites
- Access to a Salesforce org and a user authorized to perform the actions in the selected tests
- Salesforce credentials and, when using JWT or MFA flows, the corresponding Connected App/private key or MFA secret

## Setup

Create and activate a virtual environment, then install the listed Python dependencies:

```powershell
py -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
```

Install any additional Robot Framework libraries required by the selected suite and the Copado CRT libraries through your organization's approved setup process.

## Configuration and secrets

The Salesforce UI suites expect credentials and settings to be supplied as Robot Framework variables. In Copado CRT, configure them in the appropriate Variables and Sensitive Variables sections. Common variables include:

| Variable | Purpose |
| --- | --- |
| `login_url` | Salesforce org login URL |
| `username` | Salesforce username |
| `password` | Salesforce password |
| `secret` | Optional MFA secret, when required |
| `jwt_client_id`, `private_key` | JWT authentication example |
| `client_id`, `persona_username`, `server_key` | External Client App example |

Use your organization's secret store or a local, untracked Robot Framework variable file for standalone runs. Never commit credentials, private keys, or MFA secrets. Some API examples also contain demo-specific configuration; review and replace it with an approved value before use.

The org configuration module reads `SALESFORCE_LOGIN_URL`, `SALESFORCE_CLIENT_ID`, `SALESFORCE_USERNAME`, and `SALESFORCE_API_VERSION` from the process environment. The current Python client is a scaffold: its `connect` method is not implemented, so the org connection test is not a working authentication flow yet.

## Running tests

Run the dependency/environment smoke test with Robot Framework:

```powershell
robot --outputdir results tests\robot_environment_check.robot
```

Run an individual Salesforce UI suite after configuring its required CRT variables and browser:

```powershell
robot --outputdir results tests\E2E_SalesforceFlow.robot
```

To run a different suite, pass its `.robot` file or directory to `robot`. For example:

```powershell
robot --outputdir results tests\API_Automation\Non_SalesforceAPI_Automation\Non_SalesforceAPI_Automation.robot
```

The API suite contacts the external ReqRes demo service, so availability and service-side limits apply. UI tests create or modify records in the configured Salesforce org; use a test org and review each scenario before execution.

## Reports

Robot Framework writes `output.xml`, `log.html`, and `report.html` to the directory passed with `--outputdir`. Open `report.html` for the execution summary and `log.html` for step-level details. The repository also contains sample reports under `results/` and `results_OLD/`; new runs will generate fresh output.

## Current status

This is an evolving test-automation portfolio. Salesforce UI scenarios and API examples illustrate the framework patterns, while the Org Intelligence Layer remains under development. Confirm suite-specific variables, libraries, permissions, and Salesforce page behavior in your own environment before relying on a run.
