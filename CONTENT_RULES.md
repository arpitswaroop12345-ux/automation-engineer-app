# Content rules (lessons, Study more, parts)

Asked for by the app owner (report QmCMQ3xz1Vxua89Kv7ol, 2026-12-07): "content must be fresher friendly; standards must be inside Study more".

## Main lesson text (what everyone reads)

1. Write for a fresher who has never seen the topic. Start with **what it is** (a definition in plain words), then **why it is used**, then **where you will see it**.
2. No standard numbers or grade codes in the main text (IS 2062, EN8, SS304, 6061-T6, ISO 4063 …). Say what the material or rule is in words ("ordinary low-carbon steel", "the grade for salt water"). Put the codes in Study more.
3. Explain every new word the first time it is used. If a word needs another chapter, say which one.
4. Short sentences, one idea each. Use an everyday comparison where it helps.
5. Numbers are welcome when they teach something (3 times lighter, 1/3 as stiff), with units explained.

## Study more (deeper, optional)

- This is where grades, standards, tables of sizes, formulas and worked examples go.
- Even here, explain a code before using it (for example "What a grade name means" before a table of grades).

## Part pages

- Every part has a definition in `lib/data/part_definitions.dart` ("What is it?"), shown first. A test checks that every part has one.

## Checks before release

- Read the new text as a fresher: could they answer "What is it and why is it used?" from the main text alone?
- After changing lessons, upload the English text and then run `node tool/translate_hi.js translate` and `upload`.
