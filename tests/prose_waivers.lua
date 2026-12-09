-- tests/prose_waivers.lua — what the kit's US-English gate MUST NOT correct here.
--
-- Read by `tests/_kit/test_prose.lua` (localization-5). Per FILE and per WORD, never per file
-- alone: a whole-file waiver hides every OTHER British spelling in a file this repo edits often.
-- Every entry carries its reason.

return {
    waived = {
        -- The seed bundles' DIFF.md files need no entry: the kit skips docs/seed-research/ whole from
        -- revision 73 (LibKa0s v1.130.0), so the entry the 2026-11-25 Forever bundle had suppressed
        -- nothing and was dropped.
        -- GAME DATA: smoke row BANDS-12 (RangeMaster#20) quotes the Band sets page's read-out as
        -- the WoW Forever client writes it, the spell's own name for 20271, so the owner can match
        -- what the page shows. Every other mention in authored text uses the US "Judgment".
        ["docs/smoke-tests.md"] = { ["judge" .. "ment"] = true },
    },
}
