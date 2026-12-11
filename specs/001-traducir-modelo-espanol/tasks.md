# Tasks: Traducción integral del modelo al español

**Input**: Design documents from `/specs/001-traducir-modelo-espanol/`

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, quickstart.md

**Organization**: Tasks are grouped by user story so every localized increment can be completed
and validated independently.

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Preserve baselines and map every visible model object before editing.

- [X] T001 Capture baseline TMDL inventory for tables and columns in
  `Contoso Sales Sample for Power BI Desktop.SemanticModel/definition/tables/`
- [x] T002 Capture baseline measure inventory and names in
  `Contoso Sales Sample for Power BI Desktop.SemanticModel/definition/tables/Medidas.tmdl`
- [x] T003 Capture baseline relationship inventory in
  `Contoso Sales Sample for Power BI Desktop.SemanticModel/definition/relationships.tmdl`
- [x] T004 Capture baseline report field bindings and model link in
  `Contoso Sales Sample for Power BI Desktop.Report/definition/`
- [ ] T005 [P] Record baseline DAX values for at least ten contexts in
  `specs/001-traducir-modelo-espanol/quickstart.md`

**Checkpoint**: Complete baseline inventory before implementation.

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Establish shared localization rules that preserve technical identities.

- [x] T006 Create the Spanish naming map for the 14 existing tables and hidden/system tables in
  `specs/001-traducir-modelo-espanol/data-model.md`
- [x] T007 Create the Spanish column naming map with source-column preservation in
  `specs/001-traducir-modelo-espanol/data-model.md`
- [x] T008 Create the Spanish measure naming map following the existing `Medida` convention in
  `Contoso Sales Sample for Power BI Desktop.SemanticModel/definition/tables/Medidas.tmdl`
- [x] T009 Verify that `Localized Semantic Object.Technical identifier` and
  `Localized Semantic Object.Visibility` from `data-model.md` are covered for every hidden key
- [x] T010 Verify that the report model reference remains
  `../Contoso Sales Sample for Power BI Desktop.SemanticModel` in
  `Contoso Sales Sample for Power BI Desktop.Report/definition.pbir`

**Checkpoint**: Foundation ready; visible names, descriptions and culture can be localized.

---

## Phase 3: User Story 1 - Consultar el modelo con nombres en español (Priority: P1) 🎯 MVP

**Goal**: Expose Spanish table, column and measure names while preserving technical identifiers.

**Independent Test**: Reload the PBIP and verify that the field panel shows complete Spanish names,
relationships resolve, and representative DAX values remain equal.

### Implementation for User Story 1

- [x] T011 [P] [US1] Localize visible table names in
  `Contoso Sales Sample for Power BI Desktop.SemanticModel/definition/tables/Channel.tmdl`
- [x] T012 [P] [US1] Localize visible table names in
  `Contoso Sales Sample for Power BI Desktop.SemanticModel/definition/tables/Sales.tmdl`
- [x] T013 [P] [US1] Localize visible table names in
  `Contoso Sales Sample for Power BI Desktop.SemanticModel/definition/tables/Stores.tmdl`
- [x] T014 [P] [US1] Localize visible table names in
  `Contoso Sales Sample for Power BI Desktop.SemanticModel/definition/tables/Promotion.tmdl`
- [x] T015 [P] [US1] Localize visible table names in
  `Contoso Sales Sample for Power BI Desktop.SemanticModel/definition/tables/Product.tmdl`
- [x] T016 [P] [US1] Localize visible table names in
  `Contoso Sales Sample for Power BI Desktop.SemanticModel/definition/tables/ProductSubcategory.tmdl`
- [x] T017 [P] [US1] Localize visible table names in
  `Contoso Sales Sample for Power BI Desktop.SemanticModel/definition/tables/ProductCategory.tmdl`
- [x] T018 [P] [US1] Localize visible table names in
  `Contoso Sales Sample for Power BI Desktop.SemanticModel/definition/tables/Geography.tmdl`
- [x] T019 [P] [US1] Localize visible table names in
  `Contoso Sales Sample for Power BI Desktop.SemanticModel/definition/tables/Calendar.tmdl`
- [x] T020 [P] [US1] Localize visible table names and keep the `Medida` folder in
  `Contoso Sales Sample for Power BI Desktop.SemanticModel/definition/tables/Medidas.tmdl`
- [x] T021 [US1] Localize all visible column labels while preserving
  `Localized Semantic Object.Technical identifier`, `Localized Semantic Object.Source origin`,
  and `Localized Semantic Object.Visibility` rules from `data-model.md`
  in `Contoso Sales Sample for Power BI Desktop.SemanticModel/definition/tables/`
- [x] T022 [US1] Preserve hidden relationship-key visibility and all existing technical keys while
  updating visible names in
  `Contoso Sales Sample for Power BI Desktop.SemanticModel/definition/relationships.tmdl`
- [x] T023 [US1] Localize all measure labels and comments without changing DAX expressions or
  lineage tags in
  `Contoso Sales Sample for Power BI Desktop.SemanticModel/definition/tables/Medidas.tmdl`
- [x] T024 [US1] Reload the TMDL and verify 100% coverage of visible table, column and measure names
  in `Contoso Sales Sample for Power BI Desktop.SemanticModel/`
- [ ] T025 [US1] Compare at least ten baseline and localized DAX contexts and verify tolerance zero
  in `specs/001-traducir-modelo-espanol/quickstart.md`

**Checkpoint**: Spanish names are complete and functional equivalence is validated.

---

## Phase 4: User Story 2 - Comprender cada elemento del modelo (Priority: P2)

**Goal**: Add clear Spanish descriptions for business-facing tables, columns and measures.

**Independent Test**: Open model properties and verify every applicable object has a Spanish
description, while hidden technical keys remain undocumented only when descriptions add no value.

### Implementation for User Story 2

- [x] T026 [P] [US2] Add Spanish descriptions for business-facing table objects according to
  `Localized Semantic Object.Description` in `data-model.md` across
  `Contoso Sales Sample for Power BI Desktop.SemanticModel/definition/tables/`
- [x] T027 [P] [US2] Add Spanish descriptions for visible sales, product and store columns in
  `Contoso Sales Sample for Power BI Desktop.SemanticModel/definition/tables/Sales.tmdl`,
  `Contoso Sales Sample for Power BI Desktop.SemanticModel/definition/tables/Product.tmdl`, and
  `Contoso Sales Sample for Power BI Desktop.SemanticModel/definition/tables/Stores.tmdl`
- [x] T028 [P] [US2] Add Spanish descriptions for calendar and geography columns in
  `Contoso Sales Sample for Power BI Desktop.SemanticModel/definition/tables/Calendar.tmdl` and
  `Contoso Sales Sample for Power BI Desktop.SemanticModel/definition/tables/Geography.tmdl`
- [x] T029 [P] [US2] Add Spanish descriptions for promotion and channel columns in
  `Contoso Sales Sample for Power BI Desktop.SemanticModel/definition/tables/Promotion.tmdl` and
  `Contoso Sales Sample for Power BI Desktop.SemanticModel/definition/tables/Channel.tmdl`
- [x] T030 [US2] Add Spanish descriptions for all measures while preserving comments and DAX
  expressions in
  `Contoso Sales Sample for Power BI Desktop.SemanticModel/definition/tables/Medidas.tmdl`
- [x] T031 [US2] Audit hidden keys and generated date tables against
  `Localized Semantic Object.Visibility` in `data-model.md` in
  `Contoso Sales Sample for Power BI Desktop.SemanticModel/definition/tables/`
- [x] T032 [US2] Verify no visible business table, column or measure lacks a Spanish description
  where required in `specs/001-traducir-modelo-espanol/quickstart.md`

**Checkpoint**: Every applicable model object has useful Spanish documentation.

---

## Phase 5: User Story 3 - Mantener el informe y la cultura coherentes (Priority: P3)

**Goal**: Configure Spanish culture and ensure the existing PBIR report resolves localized fields.

**Independent Test**: Reopen the PBIP, reload the report and confirm relative model binding,
regional formats and zero orphaned localized fields.

### Implementation for User Story 3

- [x] T033 [US3] Add or update the Spanish culture definition in
  `Contoso Sales Sample for Power BI Desktop.SemanticModel/definition/cultures/es-ES.tmdl`
- [x] T034 [US3] Register the Spanish culture and retain required fallback metadata in
  `Contoso Sales Sample for Power BI Desktop.SemanticModel/definition/model.tmdl`
- [x] T035 [US3] Update Spanish linguistic metadata only in
  `Contoso Sales Sample for Power BI Desktop.SemanticModel/definition/cultures/es-ES.tmdl`
- [ ] T036 [US3] Verify report-level field resolution and update only orphaned PBIR bindings in
  `Contoso Sales Sample for Power BI Desktop.Report/definition/pages/681daf0bdb52e87508a4/page.json`
- [x] T037 [US3] Preserve the relative sibling-model dataset reference in
  `Contoso Sales Sample for Power BI Desktop.Report/definition.pbir`
- [ ] T038 [US3] Run full Desktop reload and verify no relationship, field or report binding is broken
  in `specs/001-traducir-modelo-espanol/quickstart.md`

**Checkpoint**: Spanish culture and report resolution are complete.

---

## Phase 6: Polish & Cross-Cutting Concerns

**Purpose**: Final inventory, documentation and limitation reporting.

- [x] T039 [P] Compare final visible names and descriptions against the baseline inventory in
  `specs/001-traducir-modelo-espanol/quickstart.md`
- [x] T040 [P] Verify `sourceColumn`, partitions, lineage tags and relationship GUIDs remain unchanged
  in `Contoso Sales Sample for Power BI Desktop.SemanticModel/definition/`
- [x] T041 [P] Verify no stored value or import partition was translated or replaced in
  `Contoso Sales Sample for Power BI Desktop.SemanticModel/definition/tables/`
- [x] T042 Document passed, blocked and unexecuted validation evidence in
  `specs/001-traducir-modelo-espanol/quickstart.md`
- [ ] T043 Run the final quickstart validation and record outcome in
  `specs/001-traducir-modelo-espanol/quickstart.md`

---

## Dependencies & Execution Order

- **Phase 1** has no dependencies and starts immediately.
- **Phase 2** depends on Phase 1 and blocks every user story.
- **US1** depends on Phase 2 and is the MVP.
- **US2** depends on Phase 2; it can run after US1 or in parallel if the TMDL inventory is stable.
- **US3** depends on the localized field names and descriptions needed for report resolution.
- **Polish** depends on US1, US2 and US3.

## Parallel Execution Examples

### User Story 1

- T011-T020: Different TMDL table files can be localized in parallel.
- T021 requires T011-T020 and updates the remaining column files.
- T022-T023 must follow T021 and avoid conflicting relationships/measure expressions.

### User Story 2

- T027-T029: Different TMDL files can be documented in parallel.
- T026 and T030 can run in parallel once the description wording inventory is defined.
- T031-T032 run after description tasks.

### User Story 3

- T033-T035 configure culture artifacts.
- T036-T037 validate report binding and model reference.
- T038 runs after culture and report tasks.

## Implementation Strategy

### MVP First

1. Complete Setup and Foundational phases.
2. Complete US1 visible names.
3. Stop and validate field-panel coverage, relationships and DAX equivalence.

### Incremental Delivery

1. Add US1 names.
2. Add US2 descriptions.
3. Add US3 culture/report coherence.
4. Complete cross-cutting validation.

**Suggested MVP scope**: US1 only.
