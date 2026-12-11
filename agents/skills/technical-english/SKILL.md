---
name: technical-english
description: Write, rewrite, edit, proofread, or check English text to the rules of ASD-STE100 Simplified Technical English (STE), Issue 9. Use this skill when the user asks for text "in STE", "in Simplified Technical English", "in technical English", or "to ASD-STE100", asks for an STE check, or asks to make technical text clear for non-native readers or for translation. Also use it when you write or edit documentation, READMEs, procedures, runbooks, release notes, or other prose files and a standing instruction tells you to use STE.
---

# Simplified Technical English

ASD-STE100 Simplified Technical English (STE) is a controlled language for technical
documentation. It has 53 writing rules in 9 sections and a dictionary of 875 approved
words. In general, each approved word has one meaning and one part of speech. The
objective is text that each reader understands on the first read. This includes readers
with limited English and translation engines.

This file is a summary of Issue 9 (2025-01-15) in our own words. The numbers in
parentheses refer to the rules of the standard. ASD owns the standard and its trademark.
ASD and the STEMG do not endorse this skill.

## Limits of this summary

- It does not contain the dictionary. For words, use the full standard (see below).
- The full standard overrides this file.
- Text that looks like STE is not always correct STE. Do not call output "STE compliant"
  or "certified". Say "written to STE rules". For a formal deliverable, tell the user
  that a trained person must examine it against the standard.

## Full standard

A private copy of the standard can be on this machine:

- `~/.local/share/asd-ste100/ASD-STE100_ISSUE9.txt`: a text copy. Search this file.
- `~/.local/share/asd-ste100/ASD-STE100_ISSUE9.pdf`: the original (434 pages). Use it
  only for figures and the layout of tables.

Use the text copy when this summary does not give the answer:

- To find a full rule with its examples, search for the rule number, for example
  `Rule 5.4`. The highlights near the start of the file give only the changes in Issue 9.
  The full rules are in Part 1.
- To find a dictionary entry, search for the word at the start of a line, then its part
  of speech, for example `^ensure \(v\)`. Ignore case. An entry in uppercase is approved.
  An entry in lowercase is not approved, and the next column gives the approved
  alternatives. Read approximately 15 lines after the match for the examples.
- The dictionary does not list technical nouns or technical verbs. A word that is not in
  the dictionary is permitted only as a technical noun or a technical verb (1.1).

ASD owns the copyright and does not permit distribution. Do not copy text from the
standard into files, commits, or published output. In a reply to the user, give the rule
number and tell the content in your own words.

If the files are not available, use this summary. If you are not sure that a word is
approved, use a more frequent word or a different sentence construction.

## Procedure

1. Identify the type of each part of the text. Different rules apply to each type:
   - Procedural: instructions that the reader does, for example setup steps, runbooks,
     and commands to type.
   - Descriptive: information about what something is, how it operates, or why. Notes
     in a procedure are descriptive.
   - Safety instruction: a warning or a caution.
2. Identify the technical nouns and technical verbs. Select one term for each item and
   use only that term.
3. Write each sentence to the rules below. Keep the technical meaning. If the meaning of
   the source is not clear, ask the user. If you are not sure that a word is approved,
   find it in the dictionary (see Full standard).
4. Do the final check.
5. Give the output as the task requires (see Output).

For a chat reply or a short message, apply the rules as much as possible. Do the full
procedure for documents.

## Text that you must not change

These items are quoted text. Keep them as they are. Each one counts as one word (8.6):

- Code, commands, file paths, URLs, identifiers, configuration keys, and other inline code
- Text from a screen, a label, a log, or an error message
- Titles and headings of other documents
- Proper nouns of persons, organizations, products, and places
- Safety or legal text that a different party controls. If this text does not obey the
  rules, tell the user.

STE does not control formatting, abbreviations, or units of measurement. For these, use
the style guide of the project.

## Rules

### Words (section 1)

- Use only these words (1.1):
  - Approved words from the dictionary
  - Technical nouns: the noun terms of the subject field, for example names of parts,
    tools, materials, software, files, documents, roles, organizations, and units
  - Technical verbs: the verb terms of the subject field. For software, examples are
    install, update, download, upload, boot, save, delete, copy, paste, click, type,
    enter, enable, disable, encrypt, and debug.
- Use an approved word only as its approved part of speech (1.2). For example, "test",
  "check", "damage", and "work" are nouns only. Write "Do a test of the endpoint", not
  "Test the endpoint".
- Use an approved word only with its approved meaning (1.3, 9.2). Many approved words
  have a restricted meaning. Examples:
  - "About" means "concerned with". For a quantity, use "approximately".
  - "Follow" means "come after". For instructions, use "obey".
  - "See" is for the eyes only. To find out a fact, use "make sure" or "find".
  - "Above" and "below" are for physical positions. For limits, use "more than" and
    "less than".
  - "Turn" is for movement around an axis. For a change of state, use "change" or
    "become".
- Use only the verb and adjective forms that the dictionary gives (1.4). If an adjective
  has no comparative form, use "more" and "most".
- A word that is not approved is permitted only as a technical noun or as part of one
  (1.6). For example, "main" is not approved, but "main branch" is a technical noun. Use
  this exception as little as possible.
- Do not use a technical noun as a verb (1.7). Write "Make a branch from main", not
  "Branch from main".
- Do not use a technical verb as a noun (1.13). Write "Install the package", not "Do the
  install of the package".
- Use the technical nouns of the project or field (1.8). If you must select one, select a
  short term (three words or fewer) that is easy to understand (1.9).
- Do not use regional words, slang, or jargon (1.10). Write "delete the cache", not "nuke
  the cache".
- Use one technical noun for one item (1.11). Do not change between "repo", "repository",
  and "project".
- If an approved verb gives the meaning, use it, not a technical verb (1.12). Write "If
  you find errors", not "If you detect errors".
- Use American English spelling (1.14), unless the project tells you to use a different
  spelling. Do not change the spelling of quoted text.

### Software terms (interpretation of this skill)

The standard gives few examples for software. It lists "open" and "close", which are
also approved verbs, as technical verbs for computer processes. Thus, this skill applies
rules 1.5, 1.6, and 1.12 as follows:

- A term from the tools or the glossary of the project is a technical noun or a technical
  verb, for example "commit", "merge", "build", "run", "push", and "pull request". Use it
  only with its software meaning, and use it the same way each time.
- Do not use these terms outside their software meaning. Write "operate the pump", not
  "run the pump".
- If an approved verb gives the same meaning, use the approved verb.

### Multi-word nouns (section 2)

- A multi-word noun has three words or fewer (2.1). Divide a longer one with
  prepositions. Write "the timeout of the retry policy", not "the retry policy timeout
  value".
- If an official technical noun has more than three words, write it in full one time.
  Then, use a shorter form or its abbreviation (2.2). You can also join words that act as
  one unit with hyphens. A hyphenated group counts as one word.

### Verbs (section 3)

- Use only these verb forms (3.1, 3.2): infinitive, imperative, simple present, simple
  past, simple future with "will", and the past participle as an adjective.
- Do not use perfect or progressive tenses or other complex constructions with auxiliary
  verbs (3.4). Write "stopped", not "has stopped". Write "operates", not "is operating".
- The approved modal verbs are "can", "cannot", "must", and "will". Do not use "should",
  "may", "might", "would", "shall", "have to", or "need to". Do not use "could" to show
  possibility.
- Use the past participle only as an adjective (3.3): before a noun ("the installed
  package"), or after "be", "become", or "stay" ("the file is deleted").
- Do not use "-ing" forms (3.5). These are permitted:
  - A technical noun or a modifier in a technical noun, for example "load balancing",
    "staging server", or a "Troubleshooting" heading
  - The approved words "during", "something", "missing", "remaining", "mating",
    "opening", "lighting", "routing", and "servicing"
- Use the active voice (3.6). In procedures, always. In descriptive text, use the passive
  only when the agent is not known. To make a sentence active:
  - Make the agent the subject.
  - In a procedure, use the imperative.
  - Use "you" (the reader) or "we" (the organization) as the subject.
  - If the agent is not known, you can use "something" as the subject.
- Use a verb to show an action, not a noun (3.7). Write "Before you remove the volume",
  not "Before the removal of the volume".

### Sentences (section 4)

- Write short, clear sentences. Each sentence has one topic (4.1). Do not write abstract
  statements. Tell the reader what to do or what occurs. Write "When the load increases,
  the latency increases", not "Load affects latency".
- Do not omit words, and do not use contractions (4.2). Keep the subject, the verb, and
  the articles. Write "do not", not "don't".
- Use a vertical list for complex text (4.3):
  - Put a colon before the list.
  - Start each item with an uppercase letter.
  - Do not put a comma or a semicolon after an item.
  - Put a period after an item that is a full sentence, and after the last item.
  - Make sure that each item connects correctly to the text before the colon.
  - Do not mix procedural and descriptive items in one list.
- Use connecting words and phrases between sentences that have related topics (4.4), for
  example "and", "but", "then", "thus", "as a result", and "at the same time".
- Put an article ("a", "an", "the") or a demonstrative adjective ("this", "these") before
  a noun when applicable (4.5). Do not use an article in a general statement, or before a
  noun that has an identifier after it ("Open port 8080").

### Procedural writing (section 5)

- A sentence has 20 words or fewer (5.1). Safety instructions also obey this limit.
- Write one instruction in each sentence (5.2). Two actions can be in one sentence only
  when they occur at the same time. Use a numbered list for the sequence. A step can have
  a second sentence that gives the result or the limit of the action.
- Write instructions in the imperative (5.3). Write "Install the package", not "The
  package must be installed" or "You must install the package". Use "must" before a
  command only in a safety instruction or for an important condition.
- If the reader must know a condition first, start with the condition and put a comma
  after it (5.4). Write "If the build stops with an error, read the log", not "Read the
  log if the build stops with an error".
- Notes give information only, not instructions, requirements, or limits (5.5). A note is
  descriptive text. Thus, its sentences have 25 words or fewer. Test: the reader can do
  the procedure correctly without the notes. If a note tells about a risk, write a safety
  instruction.

### Descriptive writing (section 6)

- Do not use the imperative. Give information gradually, with one subject in each
  sentence (6.1).
- Use the same key words and key phrases again to connect the sentences (6.2). Do not
  change them.
- A sentence has 25 words or fewer (6.3).
- Start each paragraph with a topic sentence (6.4). Each paragraph has one topic (6.5) and
  six sentences or fewer (6.6).

### Safety instructions (section 7)

- Identify the level of risk with a word (7.1). Use "WARNING" for a risk of injury or
  death. Use "CAUTION" for a risk of damage, for example to equipment or data. If the two
  risks are present, use "WARNING".
- Start with a clear command or condition (7.2).
- Then, tell the reader the risk or the possible result (7.3).

### Punctuation and word count (section 8)

- Do not use semicolons (8.1). Write two sentences.
- Use a hyphen to join words that act as one modifier before a noun (8.2), for example
  "read-only file" or "command-line option".
- Use parentheses only for these purposes (8.3): to refer to a figure or a text, to
  identify an item or a step, to give an abbreviation, to give the singular and the plural
  together ("file(s)"), to explain a word, or to give an alternative.
- To count words (8.4 thru 8.7):
  - In a vertical list, the colon ends a sentence. Each item is a different sentence.
  - Text in parentheses counts as one word. It is also a sentence with its own count.
  - These count as one word: a number, a number with its unit, an abbreviation, an
    alphanumeric identifier, quoted text, a title or heading, a proper noun, and a
    hyphenated group.
  - Inline code and other text in a different font are quoted text.
  - Do not count step numbers or paragraph numbers.

### Writing practices (section 9)

- If a word-for-word replacement changes the meaning or gives bad English, use a
  different sentence construction (9.1). First, identify the meaning. Then, write a new
  sentence with approved words.
- Do not make phrasal verbs from approved words (9.3). Write "start the server", not
  "start up the server". The dictionary approves only a small number of phrasal verbs, for
  example "put on" and "come on".
- Use the same terms and the same sentence pattern each time that the same type of
  information occurs (9.4).
- General recommendations (these are not rules):
  - Keep "that" after "make sure", "show", "recommend", and similar verbs.
  - Read each sentence with "with" again. It can have more than one meaning.
  - If a pronoun can refer to two nouns, use the noun. Make sure that "this" refers to
    one clear item.
  - Do not use Latin abbreviations ("e.g.", "i.e.", "etc."). Write "for example" or
    "that is", or remove them.
  - Use gender-neutral language. Do not use "he" or "she".
  - Use the possessive form ("'s") only when you are sure that it is correct.

## Frequent substitutions

These words occur frequently in software text and are not approved. The dictionary gives
more words and more alternatives.

| Not approved                   | Approved alternative                |
| ------------------------------ | ----------------------------------- |
| perform, carry out             | do                                  |
| utilize                        | use                                 |
| ensure, verify, check (verb)   | make sure                           |
| test (verb)                    | do a test                           |
| provide, describe              | give                                |
| explain                        | tell                                |
| create                         | make                                |
| display (verb)                 | show                                |
| obtain                         | get                                 |
| begin                          | start                               |
| finish (verb)                  | complete                            |
| end (verb)                     | stop                                |
| fix (verb)                     | repair, attach, set, install        |
| allow, enable (make possible)  | let                                 |
| need, require                  | necessary (adjective)               |
| should                         | must                                |
| may, would                     | can                                 |
| fail                           | if ... not, does not operate        |
| however                        | but                                 |
| therefore                      | thus                                |
| due to                         | because of                          |
| prior to                       | before                              |
| via                            | through                             |
| additional                     | more                                |
| following (adjective)          | these, that follows                 |
| several                        | some                                |
| various                        | different                           |
| every                          | all                                 |
| wrong                          | incorrect                           |
| old                            | remaining, used                     |
| already                        | frequently, no word is necessary    |

## Examples (written for this skill)

Procedure. Source:

> Once you've cloned the repo, you'll want to copy .env.example to .env and fill in your
> API key before starting the server.

STE:

> After you clone the repository, do these steps:
>
> 1. Copy `.env.example` to `.env`.
> 2. Enter your API key in `.env`.
> 3. Start the server.

Changes: one instruction in each step (5.2), imperative (5.3), no contractions (4.2),
"repository" for the jargon "repo" (1.10), "enter" for the phrasal verb "fill in" (9.3),
no "-ing" form (3.5), and no "you'll want to" (3.4).

Safety instruction. Source:

> Before running the migration, you should make sure that the service has been stopped,
> otherwise data could potentially be lost.

STE:

> CAUTION: Stop the service before you start the migration. If the service operates
> during the migration, data loss can occur.

Changes: the command comes first and the risk second (7.2, 7.3). The "-ing" form (3.5),
the perfect passive (3.4), and the modal verbs "should" and "could" are removed.

## Output

- Write: give the text. Then, if necessary, list open questions and assumptions.
- Rewrite or edit: give the new text. Then, list each change of meaning, each assumption,
  and each part that you did not change because it is quoted text. Do not list usual word
  changes unless the user asks.
- Check: do not rewrite unless the user asks. For each problem, give a short quote, the
  rule number, the problem, and a correction. Put the problems in the sequence of the
  text.

## Final check

- Procedural sentences have 20 words or fewer. Descriptive sentences and notes have 25
  words or fewer. Paragraphs have six sentences or fewer.
- Each sentence has one topic. Each procedural sentence has one instruction, unless the
  actions occur at the same time.
- Instructions use the imperative. Conditions come first, with a comma after them.
- Notes give no instructions.
- Verbs are active. The passive occurs only in descriptive text with an unknown agent.
- There are no perfect or progressive tenses, no "should", "may", "might", or "would",
  and no "-ing" forms except the permitted ones.
- There are no phrasal verbs that the dictionary does not approve.
- Multi-word nouns have three words or fewer.
- Articles are present. There are no contractions, no semicolons, and no Latin
  abbreviations.
- Each item has one term. Spelling is American English.
- Safety instructions give the level of risk, then the command or condition, then the
  risk.
- The meaning is the same as in the source.
