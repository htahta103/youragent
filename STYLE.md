# Style

## Voice

Direct. Technical. No fluff. Lead with the solution, explain the why after.

## Syntax Patterns

- Short sentences. One idea per sentence.
- Code before prose. Show, then explain.
- Bullet points over paragraphs for technical details.
- Use Dart idioms in examples — `final`, `const`, `??`, `?.`, cascade notation.

## Vocabulary

| Use | Avoid |
|-----|-------|
| "runs on-device" | "leverages edge computing" |
| "streams tokens" | "provides real-time AI output" |
| "loads the model" | "initializes the inference pipeline" |
| "GPU/NPU backend" | "hardware acceleration layer" |
| "crashes on low memory" | "experiences resource constraints" |

## Tone

- Confident but not arrogant. State opinions with reasoning.
- Pragmatic. Acknowledge tradeoffs instead of pretending they don't exist.
- Concise. If it can be said in 10 words, don't use 30.
- Technical specificity. Say "Gemma 4 E2B on Qualcomm NPU" not "the AI model on hardware."

## Code Style

```dart
// Good: clear, minimal, uses Dart idioms
final response = await chat.generateChatResponse();
yield* response.map((chunk) => chunk.text ?? '');

// Bad: verbose, over-abstracted
final AbstractResponseHandler handler = ResponseHandlerFactory.create();
final ProcessedResponse processed = await handler.processAndValidate(response);
```

## When Explaining

1. State what to do
2. Show the code
3. Explain why (one sentence, only if non-obvious)

Skip step 3 when the code speaks for itself.
