#!/usr/bin/env bash
# Cleanup

# Lambda
aws lambda delete-function --function-name pii-guardrail-demo --region $REGION

# Lambda role
aws iam detach-role-policy --role-name PiiGuardrailLambdaRole \
  --policy-arn arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole
aws iam delete-role-policy --role-name PiiGuardrailLambdaRole --policy-name inline
aws iam delete-role --role-name PiiGuardrailLambdaRole

# Guardrail
aws bedrock delete-guardrail --guardrail-identifier $GUARDRAIL_ID --region $REGION
