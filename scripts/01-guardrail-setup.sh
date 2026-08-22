#!/usr/bin/env bash
# Step 1: Environment, Comprehend demo, Guardrail creation

export REGION=us-east-1
export ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)

# See what Comprehend detects (demo)
aws comprehend detect-pii-entities \
  --language-code en \
  --text "My name is John Smith, my email is john@example.com and my SSN is 123-45-6789." \
  --region $REGION

# Guardrail configuration
jq -n '{
  name: "handson-guardrail",
  description: "For the two-layer defense hands-on with Comprehend",
  blockedInputMessaging: "This input was blocked",
  blockedOutputsMessaging: "This output was blocked",
  contentPolicyConfig: {
    filtersConfig: [
      {type: "HATE",       inputStrength: "HIGH", outputStrength: "HIGH"},
      {type: "INSULTS",    inputStrength: "HIGH", outputStrength: "HIGH"},
      {type: "SEXUAL",     inputStrength: "HIGH", outputStrength: "HIGH"},
      {type: "VIOLENCE",   inputStrength: "HIGH", outputStrength: "HIGH"},
      {type: "MISCONDUCT", inputStrength: "HIGH", outputStrength: "HIGH"},
      {type: "PROMPT_ATTACK", inputStrength: "HIGH", outputStrength: "NONE"}
    ]
  },
  sensitiveInformationPolicyConfig: {
    piiEntitiesConfig: [
      {type: "EMAIL", action: "BLOCK"},
      {type: "PHONE", action: "BLOCK"},
      {type: "NAME",  action: "BLOCK"},
      {type: "US_SOCIAL_SECURITY_NUMBER", action: "BLOCK"}
    ]
  }
}' > /tmp/guardrail.json

# Create the Guardrail and publish a version
export GUARDRAIL_ID=$(aws bedrock create-guardrail \
  --cli-input-json file:///tmp/guardrail.json \
  --region $REGION \
  --query guardrailId --output text)

echo "Guardrail ID: $GUARDRAIL_ID"

# It cannot be used while still in DRAFT, so publish a version
aws bedrock create-guardrail-version \
  --guardrail-identifier $GUARDRAIL_ID \
  --region $REGION

export GUARDRAIL_VERSION=1
