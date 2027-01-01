# Candidates: LibKa0s v1.149.0 -> v1.150.0

Read from the library's `CHANGELOG.md` block v1.150.0 and `docs/api/ForeverDB/version-12.6.3.1.1.2-docs.md`.

- **Delivered by the copy alone:** kit revision 84, whose degradation check covers `RecipeTaught`. No suite here uses it.
- **Candidates:** none. The one new surface, `ForeverDB.RecipeTaught(spellID)`, says who teaches a recipe. This addon reads
  no ForeverDB and prunes it.
