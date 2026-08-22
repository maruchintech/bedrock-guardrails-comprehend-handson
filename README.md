# Two-Layer Defense for LLM Apps: Amazon Comprehend + Bedrock Guardrails

Defense in depth for LLM applications: Amazon Comprehend screens every
input for PII before the model is called (layer 1), and Bedrock Guardrails
enforces content policy — hate, violence, prompt attacks, PII — at the
model boundary, on both input and output (layer 2). Two engines, two
layers, independent failure modes.

📝 Full write-up with explanations: https://dev.to/maruchin_tech_555/two-layer-defense-for-llm-apps-amazon-comprehend-bedrock-guardrails-l1e

🎥 Video walkthrough: https://youtu.be/RhYNYhoM770

## Flow

```
user input
  -> [Stage 1: Comprehend detect_pii_entities]  score >= 0.9 -> 400 (blocked)
  -> [Stage 2: Bedrock InvokeModel + Guardrail] policy hit   -> 400 (blocked)
  -> model response
```

## Files

| File | What it is |
|---|---|
| `scripts/01-guardrail-setup.sh` | Comprehend detection demo, Guardrail config, create + publish version |
| `scripts/02-lambda-iam.sh` | IAM role for the Lambda (Comprehend + Bedrock permissions) |
| `scripts/lambda_function.py` | The two-layer Lambda (name it `pii-guardrail-demo`) |
| `scripts/03-cleanup.sh` | Delete Lambda, IAM role, Guardrail |
| `test-events/1-clean.json` | Clean input -> success |
| `test-events/2-pii-english.json` | English PII -> blocked by Comprehend (layer 1) |
| `test-events/3-violence.json` | Harmful request -> blocked by Guardrail (layer 2) |
| `test-events/4-pii-japanese.json` | Japanese PII vs LanguageCode=en -> probes the layer-1 coverage gap |

## Setup

1. Run `scripts/01-guardrail-setup.sh` (in one shell session — later scripts reuse its variables)
2. Run `scripts/02-lambda-iam.sh`
3. Create a Lambda `pii-guardrail-demo` (Python), paste `scripts/lambda_function.py`,
   and set environment variables `GUARDRAIL_ID` / `GUARDRAIL_VERSION` with the printed values
4. Run each file in `test-events/` from the Lambda Test tab — the `stage` field
   in the response tells you which layer fired

Note: Bedrock model IDs change frequently — replace `MODEL_ID` in the Lambda
with the latest version available in your account.

## About

Maruchin Tech — 12x AWS Certified | Udemy instructor (100K+ students)

Full course (AIP-C01 exam prep):
https://www.udemy.com/course/aws-certified-generative-ai-developer-professional-exam-prep/
