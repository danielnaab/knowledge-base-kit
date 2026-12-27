---
status: working
---
# Guides policy

A guide says what a good document of one type looks like, why, and how it stays current. A type is a kind of
document a knowledge base keeps many of, for example session records. A guide goes with a template, as in the
[Good Docs Project](https://www.thegooddocsproject.dev/). The template shows a document's parts. Write a guide when
the [Evolve KB playbook](../playbooks/evolve-kb.md#pain-triggers) calls for one. The kit ships no guides for specific
types.

## What a guide is for

An agent follows the guide when it edits a document in place. A reviewer checks the document against it. Documents
stay hand-editable. Never generate a document from a guide. A generating prompt tends to become a second copy of the
document. A guide is canonical for a document's form and upkeep, never for its facts. Facts follow their sources
([Authority policy](authority.md)).

## What a guide contains

Every guide has the same headings, so readers and tools can find each part. Aim for 40-80 lines.

```markdown
---
status: working
applies-to: <document type or path glob>
---
# <Type> guide

<The job: who opens a document of this type, at what moment, and what they can do afterwards.>

## Qualities

1. **<What the page achieves>, because <reason>.**
   *Check:* <how a reader or reviewer can tell>.
   *Source:* <the correction or incident it came from>.

## Shape

<A sentence or two.> The [template](<path>) is a suggestion, not a checklist.

## Leave out

- Not needed: <part>, because <reason>.
- Never: <part>, because <reason>.

## When to revisit

- After <event>: compare <what> with <source>.
```

- `applies-to` is optional and is the only new key. It names the documents by type (`session-record`) or path glob
  (`notes/sessions/*.md`). Keep the frontmatter your knowledge base already requires.
- Qualities: at most five, most important first. Each is an outcome for the page, not a required section.
- Leave out: a document may omit parts the template shows.
- When to revisit: only for types whose documents are kept current. Write-once types, for example dated records
  ([Temporal layers](temporal-layers.md)), have none.
- A guide has no rule ids, no prose in table cells and no list of changes, because git has the history. It does not
  use RFC 2119 capitals (MUST, SHOULD).

## How a guide changes

- Add a quality only after a real correction, and name it in *Source:*.
- Cut a quality when reviews find no document that fails it.
- A document that departs from its guide on purpose says so in a keep note.

## Keep notes

A rule for one document only goes in an HTML comment directly above the text it governs, in the form
`keep: what; why; who, date`:

```markdown
<!-- keep: the opening story; it is why readers try the tool; <who>, <date> -->
```

Put longer reasoning in the knowledge base's records, not in separate files or frontmatter. Obsidian's reading view
hides comments, so edit in source mode. A keep note past about ten lines, or one repeated across documents of the
type, is probably a type rule. Move it to the guide.

## Staleness and review

- A kept-current document's tracked sources are its provenance `sources`
  ([Provenance policy](provenance.md#structured-provenance-optional)).
- A knowledge base that already uses OKF's `verified` and `stale_after` keys records reviews there.
- To review a document, give a person or an agent the guide, the keep notes, the document and the diff of its
  sources.
- If a knowledge base checks its guides, only a malformed guide should fail. A document that falls short of its
  guide does not. Staleness is a report, not a failure. A check does not call an LLM.

Related:
- [Evolve KB playbook](../playbooks/evolve-kb.md)
- [Style policy](style.md#document-types-and-lengths)
