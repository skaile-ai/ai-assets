---
format: decks/2
id: project-update
title: Project update
lang: en
page: 16:9
theme: neutral@1
libraries: [ core@1 ]
input:
  type: object
  required: [ project, workstreams ]
  additionalProperties: false
  properties:
    project: { type: string, minLength: 1, maxLength: 60 }
    workstreams:
      type: array
      minItems: 1
      items:
        type: object
        required: [ id, name, notes, figures ]
        additionalProperties: false
        properties:
          id: { type: string }
          name: { type: string, minLength: 1, maxLength: 40 }
          notes:
            type: array
            minItems: 1
            maxItems: 6
            items:
              type: object
              required: [ id, text ]
              additionalProperties: false
              properties:
                id: { type: string }
                text: { type: string, minLength: 1 }
          figures:
            type: array
            minItems: 1
            maxItems: 3
            items:
              type: object
              required: [ id, value, label ]
              additionalProperties: false
              properties:
                id: { type: string }
                value: { type: string }
                label: { type: string }
---

# {{project}}: where each workstream stands {#intro}

::: core/prose {#p}
One slide per workstream follows, each with its notes and its figures. {#body}
:::

# {{.name}} {#stream}
repeat: workstreams
layout: core/stack

::: core/prose {#notes}
{{.text}} {#para repeat=.notes}
:::

:::: core/columns {#cols}
::: core/prose {#figures}
Figures for {{.name}} this quarter. {#body}
:::
::: core/metrics {#kpis}
- {{.value}} | {{.label}} {#m repeat=.figures}
:::
::::
