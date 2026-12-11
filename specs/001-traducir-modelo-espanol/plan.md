# Implementation Plan: Traducción integral del modelo al español

**Branch**: `001-traducir-modelo-espanol` | **Date**: `2026-12-01` | **Spec**:
[spec.md](./spec.md)

**Input**: Feature specification from `/specs/001-traducir-modelo-espanol/spec.md`

## Summary

Localizar la experiencia visible del modelo Contoso sin alterar datos, relaciones, particiones,
identidades técnicas o lógica DAX. La implementación se hará mediante nombres visibles y
descripciones en TMDL, una cultura regional española y verificaciones manuales en el PBIP.
Las claves físicas como `sourceColumn`, `lineageTag` y claves de relación permanecerán intactas.

## Technical Context

**Language/Version**: TMDL PBIP, DAX, JSON PBIR y Power Query M

**Primary Dependencies**: Power BI Desktop, modelo semántico Contoso Import y PBIR tooling

**Storage**: Archivos PBIP locales; no se crean bases de datos ni migraciones

**Testing**: Validación TMDL offline, comparación DAX representativa y recarga/renderizado en Desktop

**Target Platform**: Power BI Desktop y archivos PBIP compatibles con Fabric

**Project Type**: Localización de artefactos semánticos y de informe

**Performance Goals**: Sin cambios medibles de rendimiento esperados; las medidas conservarán sus
expresiones o referencias equivalentes

**Constraints**: Preservar relaciones, particiones, lineage tags, vínculos PBIR y datos importados

**Scale/Scope**: 14 tablas semánticas, columnas visibles y ocultas, 21 medidas y una página PBIR

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

- **Specification traceability**: PASS. The spec defines 11 functional requirements and five
  measurable outcomes.
- **PBIP source of truth**: PASS, with TMDL and PBIR as the only implementation surfaces.
- **Native tooling**: PASS, with Desktop as the final validation platform.
- **Semantic accuracy**: PASS, because names and descriptions are separate from technical origins
  and DAX behavior is preserved.
- **Evidence and limitations**: PASS, with blocked checks explicitly documented.

No Constitution gate requires a complexity exception.

## Project Structure

### Documentation (this feature)

```text
specs/001-traducir-modelo-espanol/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
└── tasks.md
```

### Source Code (repository root)

```text
Contoso Sales Sample for Power BI Desktop.SemanticModel/
└── definition/
    ├── model.tmdl
    ├── relationships.tmdl
    ├── cultures/
    │   └── en-US.tmdl
    └── tables/
        └── 14 table/measure TMDL files

Contoso Sales Sample for Power BI Desktop.Report/
└── definition/
    ├── report.json
    └── pages/
        └── 681daf0bdb52e87508a4/page.json
```

**Structure Decision**: Modify only PBIP semantic-model and report definition files. No application
source, API, database migration or external contract is required.

## Complexity Tracking

No Constitution Check violations or justified exceptions.
