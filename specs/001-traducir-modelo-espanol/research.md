# Phase 0 Research

## Decision: Separate visible names from technical identifiers

**Decision**: Add TMDL localization metadata for visible names and descriptions while preserving
table, column and measure technical identifiers, `sourceColumn`, partition names and lineage tags.

**Rationale**: The same identifiers are referenced by relationships and report bindings. Replacing
technical identifiers would increase the risk of breaking keys and force unrelated report changes.

**Alternatives considered**:

- Rename every TMDL identifier: rejected because it requires changing relationships, DAX and report
  bindings.
- Translate only measure names: rejected because the specification requires all visible tables and
  columns.

## Decision: Use Spanish culture for localized presentation

**Decision**: Use `es-ES` for the target presentation culture if Desktop supports it, and preserve
only required fallback culture metadata.

**Rationale**: A culture affects regional formatting and linguistic metadata. Data values, source
columns and partition types remain unchanged.

**Alternatives considered**:

- Keep only en-US: rejected because it does not satisfy Spanish culture behavior.
- Translate stored data values: rejected by the specification as out of scope.

## Decision: Preserve existing report structure and update bindings only if required

**Decision**: Keep `definition.pbir` unchanged unless Desktop detects orphaned field bindings.

**Rationale**: PBIR identifies the model by relative path and field bindings may resolve through
localized field metadata without changing technical names.

**Alternatives considered**:

- Rebuild the report: rejected because it would discard approved layout and unrelated metadata.

## Decision: Use static inventory plus representative DAX validation

**Decision**: Inventory table/column/measure definitions before editing, validate TMDL loading, then
compare representative DAX contexts before and after localization.

**Rationale**: Localization is a presentation metadata change; functional equivalence is measured
with results, not by assuming unchanged expressions.

**Alternatives considered**:

- DAX verification alone: rejected because it would not cover orphaned names or PBIR bindings.
- Full data-set recomputation: deferred to Desktop because it is costlier and no threshold requires
  it.

## Resolved unknowns

- **Spanish culture identifier**: `es-ES` unless Power BI Desktop requires a different regional
  variant.
- **Name localization mechanism**: TMDL display names or equivalent object metadata, while keeping
  technical names unchanged.
- **Description mechanism**: TMDL `description` properties where supported; generated tables do not
  require business descriptions.
- **External contracts**: None.
