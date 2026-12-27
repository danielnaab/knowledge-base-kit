---
status: working
---
# Guides policy

A guide says what a good document of one type looks like and why, and how it stays current. A type here is a kind
of document a knowledge base keeps many of, such as session records or READMEs: hence a "Session record guide" or
a "README guide". A guide pairs with a template, as in the [Good Docs Project](https://www.thegooddocsproject.dev/):
the template gives the shape, the guide the standard. Write one when the
[Evolve KB playbook](../playbooks/evolve-kb.md#pain-triggers) calls for it. The kit ships no guides for specific types.

## What a guide is for

A guide is the standard an agent follows while editing a document in place, and that a reviewer checks against.
Documents stay hand-editable. A guide never generates a document: a prompt that generates one tends to grow into a
second copy of it. A guide is canonical for a document's form and upkeep, never for its facts, which follow their
sources ([Authority policy](authority.md)).

## What a guide contains

Every guide has the same headings, so a reader or a tool can find each part. Aim for 40-80 lines.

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

- `applies-to` is optional, and the only new key: it names the documents the guide covers, a type
  (`session-record`) or a path glob (`notes/sessions/*.md`). Keep whatever frontmatter your knowledge base requires.
- Qualities: at most five, most important first. Each says what the page achieves, not which section it must have.
- Leave out allows omission: a document need not have every part the template shows.
- When to revisit: only for a type whose documents are kept current. A type whose documents are written once and
  not revised, such as dated records ([Temporal layers](temporal-layers.md)), has none.
- No rule ids, no tables with prose in their cells, no list of changes (git has the history), no MUST or SHOULD in
  capitals (RFC 2119).

## How a guide changes

- Add a quality only after a real correction, and name it in *Source:*. Cut a quality when reviews find no
  document that fails it.
- A document that departs from its guide on purpose says so in a keep note.

## Keep notes

A rule for one document only goes in an HTML comment directly above the text it governs, as
`keep: what; why; who, date`:

```markdown
<!-- keep: the opening story; it is why readers try the tool; <who>, <date> -->
```

Longer reasoning goes in the knowledge base's own records, not in separate files or frontmatter. Obsidian's
reading view hides comments: edit in source mode to see them. A keep note that grows past about ten lines, or
recurs on several documents of the type, is probably a rule for the type: move it to the guide.

## Staleness and review

- A kept-current document's tracked sources are its provenance `sources`
  ([Provenance policy](provenance.md#structured-provenance-optional)). A knowledge base that already uses OKF's
  `verified` and `stale_after` keys records a review there.
- For a review, give a reviewer (a person or an agent) the guide, the keep notes, the document and the diff of its
  sources. If a knowledge base checks its guides, only a malformed guide should fail, never a document that falls
  short of one; staleness is reported, not blocking. A check does not call an LLM.

Related:
- [Evolve KB playbook](../playbooks/evolve-kb.md)
- [Style policy](style.md#document-types-and-lengths)
