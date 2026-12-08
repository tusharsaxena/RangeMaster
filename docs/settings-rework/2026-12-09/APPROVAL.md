# Settings rework 2026-12-09: lead approval

**Decision: approve-amended.** Given by the run lead's delegate on the owner's behalf, under the owner
ruling in `Ka0sAddonsCommonTasks/docs/2026-12-09-ADDON_POLISH/00_PLAN.md`. Phase 2b may run on
`02_PROPOSAL.md` as written, with the open-decision answers and the amendments below. The proposal
files stay as they are.

## Open decisions

| Q | Answer | Why |
|---|---|---|
| Q1 | **(a)** fold Visibility and Sounds into Containers > General > General | options-ui-§21 (*Shared family names*) names the *Visibility* subsection on the instance's General tab as the home. Two one-tab rail entries, one of them a single line, go. The rail drops from four entries to two, and only two of the four had real tab strips. The `shownWhen` selector `V.SINGLE_UNITS` is the exact complement of `NS.CM.IsPlates` (`settings/Containers.lua:51-53`, `modules/ContainerManager.lua:53`), so plate containers keep the behavior `hiddenFor` gave them. |
| Q2 | **(a)** rename to *Caption* / *Show band label* | Two "label" switches on one tab (D-1) is the worst find-ability problem in the panel. Only labels and locale keys change, and no path moves. |
| Q3 | **(a)** `shownWhen` instead of `disabledIf` on Width / Height and on Style | options-ui-§22 is a MUST, and D-8 is the case it names. The row key is the library's. |
| Q4 | **(a)** *Enable this container* leads alone, *Name* joins the first subsection | options-ui-§7 (U-05b) allows one unheaded setting row. It matches AuraMaster's same-day shape. |
| Q5 | **(a)** keep it a page reset and rewrite its tooltip | It has the smaller blast radius, and *Reset all settings* sits on the same tab. The tooltip has to match the act (options-ui-§12, §13). |

## The four questions

- **Easier to find?** Yes. The two label switches get separate words. The join row moves next to the
  element it changes. Layout gets three headings in place of ten bare rows. Visibility sits where every
  other Ka0s addon puts it.
- **Every schema path kept?** Yes. Every change is `page`, `group`, `subgroup`, `order`, `solo`,
  `shownWhen`, a label or a tooltip. `container.layout.joinText` keeps its path on the Number tab.
  Nothing migrates.
- **Standard or muscle memory broken for no gain?** No. The one muscle-memory cost is that the
  *Visibility* and *Sounds* rail entries go away. The gain is a standard SHOULD met, and the rows are
  still one click away on the default entry. The Display strip keeps its six tabs in the same order.
- **Churn for its own sake?** No. Every move answers a diagnosed finding (D-1 to D-8) with a cited rule.
  Frame, Spell chips, Position, the Bands tab, the General page layout and Profiles stay as they are.

## Amendments (binding on Phase 2b)

1. **Fix S-3 in Phase 2b.** Move *Band tint opacity* (`container.frame.background.bandAlpha`,
   `settings/Containers_Display.lua:182`) from `order` 130 to 140, so it no longer ties with the composed
   *Use the skin's color*. It is an `order`-only change, inside the move-only fence, and it ends a
   draw order that could swap between loads. Add a row-order case with a `-- red under:` comment.
2. **Retire the two page keys everywhere.** Remove `containers_visibility` and `containers_sounds` from
   `VALID_PAGES` (`settings/Schema.lua:749-752`) and fix the comment above it ("four rail entries"
   becomes two). Remove the `L[...]` rail-tooltip keys for the two entries from `locales/enUS.lua`. Update
   the five test references (`grep -rn 'containers_visibility\|containers_sounds' tests`) and the file
   headers of `settings/Containers.lua`, `settings/Containers_Visibility.lua` and
   `settings/Containers_Sounds.lua`. Either keep the rows in their own files, now registered to page
   `containers`, or move them into `settings/Containers.lua`, whichever is smaller. The headers must
   describe what the file draws.
3. **Row 50's tooltip loses its old dependency sentence.** The current text ends *Needs both Number and
   Text shown; the text keeps its own color and case.* (`settings/Containers_Display.lua:121`). Replace
   that sentence with the options-ui-§21 tail. Do not append the tail after it. The final text is: *Write
   the range number and the band's name as one line (28+ OOR), instead of two elements side by side. The
   text keeps its own color and case. Needs Show number and Show band label (Containers > Display >
   Text).*
4. **Rewrite the header Defaults tooltip of the Containers General entry in the same change**
   (options-ui-§13: the tooltip is rewritten with any move that changes the reset set). The rail
   sentence XC-28 fixes stays exactly as written. A row added to the reset set is not drawn on another
   page, so no extra clause is owed.
5. **Q3 wording.** Width and Height drop their `disabledIf` when they take `shownWhen`. Their tooltips
   drop *while Size is Fixed size*, because a row that only shows under Fixed size no longer needs to
   say so. Style keeps showing for an art shape while *Show dot* is off, with its rows dimmed
   (options-ui-§22, *Hidden is not disabled*).
6. **Side findings stay out of Phase 2b, except S-3 and S-4.** S-4 is covered by the CONT-7 smoke
   rewrite. S-1 (`skin.pickerSeen` reset by the General Defaults) is a behavior defect: file it as a
   GitHub issue on this repo, `state:untriaged`. S-2 (*Never* missing from *Show*), the Name-row gap
   (Q4) and the acts-after-subsection gap go to the run lead as standards gap candidates. They are not
   rows in this repo's register.
7. **Smoke sign-offs.** Clear the sign-off only on the smoke rows whose steps change (CONT-2, CONT-5,
   CONT-7, CONT-9, CONT-10, the Visibility and Sounds sections and any Layout, Number, Text or Dot row
   whose path now names a new subsection). Leave every other sign-off as it is.
