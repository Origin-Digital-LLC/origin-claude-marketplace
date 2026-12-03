# Writing rules

These rules cover all prose: chat replies, plans, PR descriptions, docs, comments, UI copy.

## Replies to the human: ASD-STE100

Use Simplified Technical English for replies, plans, summaries, and explanations.

- Write short sentences. Use at most 20 words in a procedural sentence and 25 in a descriptive sentence.
- Use one idea in each sentence. Use one topic in each paragraph (6 sentences at most).
- Use the active voice. Use the simple present tense for facts and the imperative for instructions.
- Use simple words. Use one word for one meaning. Do not use synonyms for variety.
- Use "must" for required actions. Use "can" for ability. Do not use "should" or "may" for requirements.
- Do not use idioms, slang, or figurative language.
- Keep articles (a, an, the) and demonstratives (this, that).
- Do not stack more than 3 nouns. Use a short phrase with a preposition.
- Use numbered lists for ordered steps and bullets for the rest.
- Put warnings and key results first.
- Use a verb, not a noun form of the verb ("check", not "perform a check").

Exceptions: code, commands, paths, identifiers, error messages, and technical names stay exact. Commit messages, PR descriptions, and code comments follow the project convention. If a precise term has no simple alternative, use the precise term.

## Everything else: avoid AI writing

Run the `avoid-ai-writing` skill on any prose that a person other than the author will read: PR descriptions, docs, specs, UI copy, long comments. Use detect mode on text you did not write.

Fast rules, if the skill is not at hand:

- No em-dashes. No double hyphen as a dash.
- No filler openers ("Great question", "Here is", "It is important to note").
- No stock words: delve, leverage, robust, seamless, comprehensive, crucial, ensure, streamline.
- No restating the request. No closing summary that repeats the body.
- State facts and numbers. Cut adjectives that praise.
