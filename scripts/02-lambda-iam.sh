#!/usr/bin/env bash
# Step 2: IAM role for the Lambda

cat > /tmp/lambda-trust.json << 'EOF'
{"Version":"2012-10-17","Statement":[{"Effect":"Allow","Principal":{"Service":"lambda.amazonaws.com"},"Action":"sts:AssumeRole"}]}
EOF

LAMBDA_ROLE_ARN=$(aws iam create-role \
  --role-name PiiGuardrailLambdaRole \
  --assume-role-policy-document file:///tmp/lambda-trust.json \
  --query 'Role.Arn' --output text)

aws iam attach-role-policy \
  --role-name PiiGuardrailLambdaRole \
  --policy-arn arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole

aws iam put-role-policy --role-name PiiGuardrailLambdaRole \
  --policy-name inline \
  --policy-document '{
    "Version": "2012-10-17",
    "Statement": [
      {"Effect":"Allow","Action":["comprehend:DetectPiiEntities"],"Resource":"*"},
      {"Effect":"Allow","Action":["bedrock:InvokeModel","bedrock:ApplyGuardrail"],"Resource":"*"}
    ]
  }'

echo "GUARDRAIL_ID=$GUARDRAIL_ID"
echo "GUARDRAIL_VERSION=$GUARDRAIL_VERSION"
