import json
import os
import boto3

comprehend = boto3.client('comprehend')
bedrock = boto3.client('bedrock-runtime')

GUARDRAIL_ID = os.environ['GUARDRAIL_ID']
GUARDRAIL_VERSION = os.environ['GUARDRAIL_VERSION']
MODEL_ID = 'amazon.nova-pro-v1:0'
LANGUAGE = 'en'
PII_SCORE_THRESHOLD = 0.9

def lambda_handler(event, context):
    user_input = event.get('input', '')

    # === Stage 1: PII detection with Comprehend ===
    pii_result = comprehend.detect_pii_entities(
        Text=user_input,
        LanguageCode=LANGUAGE
    )
    detected = [e for e in pii_result['Entities'] if e['Score'] >= PII_SCORE_THRESHOLD]

    if detected:
        pii_types = list({e['Type'] for e in detected})
        return {
            'statusCode': 400,
            'stage': 'comprehend',
            'message': f'Rejected because PII was detected: {pii_types}',
            'detected': detected
        }

    # === Stage 2: Bedrock InvokeModel (with Guardrail) ===
    response = bedrock.invoke_model(
        modelId=MODEL_ID,
        guardrailIdentifier=GUARDRAIL_ID,
        guardrailVersion=GUARDRAIL_VERSION,
        body=json.dumps({
            'messages': [{'role': 'user', 'content': [{'text': user_input}]}],
            'inferenceConfig': {'maxTokens': 300}
        })
    )
    body = json.loads(response['body'].read())

    # Check whether the Guardrail blocked the request
    # Note: with invoke_model, an intervention is reported via the
    # "amazon-bedrock-guardrailAction" field (stopReason may stay "end_turn")
    guardrail_action = body.get('amazon-bedrock-guardrailAction', '')
    stop_reason = body.get('stopReason', '')
    if guardrail_action == 'INTERVENED' or stop_reason == 'guardrail_intervened':
        return {
            'statusCode': 400,
            'stage': 'bedrock_guardrail',
            'message': 'Blocked by Bedrock Guardrail',
            'raw': body
        }

    return {
        'statusCode': 200,
        'stage': 'success',
        'response': body['output']['message']['content'][0]['text']
    }
