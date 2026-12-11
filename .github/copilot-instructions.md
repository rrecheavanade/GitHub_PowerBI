# Copilot instructions

## Project layout

This repository is a Power BI Project (PBIP) for the Contoso sales sample.

- `Contoso Sales Sample for Power BI Desktop.pbip` is the project entry point. It currently references the report artifact and uses the sibling semantic model by path.
- `Contoso Sales Sample for Power BI Desktop.SemanticModel/` contains the tabular model in TMDL. `definition/model.tmdl` registers tables and cultures; `definition/relationships.tmdl` defines the model relationships; table definitions are in `definition/tables/`.
- `Contoso Sales Sample for Power BI Desktop.Report/` contains the PBIR report definition. `definition.pbir` links it to `../Contoso Sales Sample for Power BI Desktop.SemanticModel`. Page metadata is under `definition/pages/`.
- `.platform` files describe the Fabric Git integration type and logical identity for the report and semantic model.

## Commands and validation

There is no general build, package, or test suite for PBIP artifacts. Validate DAX optimizations through the existing Power BI Authoring MCP (`powerbi-authoring/*`); do not invent generic shell or CI commands for model/report artifacts.

The supported editing and validation workflow is Power BI Desktop:

- Open `Contoso Sales Sample for Power BI Desktop.pbip` in Power BI Desktop.
- After semantic-model changes, refresh/import the data and verify table columns, relationships, and refresh behavior in Desktop.
- After report changes, verify the report in Desktop and confirm the report still resolves the sibling semantic model.
- Save in Desktop to keep the PBIP JSON/TMDL files consistent; avoid hand-editing generated `lineageTag`, relationship GUID, partition, or report metadata values unless the change is deliberate.

The MCP-based DAX comparison workflow is documented in `.github/tests/README.md`. The PowerShell/ADOMD.NET runner there is legacy, not the agent's validation method. Do not locate DLLs/ports, install query clients, or invoke that runner as an MCP fallback. Report unavailable or failed dynamic checks explicitly.

### Power BI MCP server

The local Power BI Authoring MCP server is provided by the VS Code extension `analysis-services.powerbi-modeling-mcp` (recommended in `.vscode/extensions.json`). Do not also register it in `.vscode/mcp.json`; duplicate servers expose overlapping tools.

- To run DAX queries or traces, connect to the model open in Power BI Desktop (`Contoso Sales Sample for Power BI Desktop`). Without Desktop, open the PBIP folder `Contoso Sales Sample for Power BI Desktop.SemanticModel/definition` for metadata only.
- Use it to read the model and to validate measures with DAX queries. Keep authoring changes in the TMDL files of this repository; do not change the Desktop or Fabric model through the MCP unless explicitly asked.
- A request to optimize a measure authorizes applying the optimization to its repository TMDL, not merely proposing it. Compare the original and candidate expressions using query-scoped `DEFINE MEASURE` definitions through MCP, then persist the change and verify the saved expression matches the tested candidate. These queries do not require reloading Desktop or changing its persisted model. Do not claim the edited measure is loaded in Desktop until it has actually been reloaded.
- Missing dynamic validation does not by itself require a proposal-only response: apply a statically justified, semantics-preserving transformation and label dynamic checks as pending. Never apply a candidate with known unauthorized output differences or bypass a permission denial; report concrete blockers when no safe edit is possible.

## Semantic model conventions

- Keep table definitions in `definition/tables/<TableName>.tmdl`. Add a new table to `definition/model.tmdl` with `ref table <TableName>`.
- Put relationships in `definition/relationships.tmdl`, not inside table files.
- Preserve the model's en-US culture and import-mode design. The model is at compatibility level 1606 and uses Power Query M partitions.
- The `Sales` table is the fact table. Dimension tables include `Channel`, `Stores`, `Geography`, `Product`, `ProductCategory`, `ProductSubcategory`, `Promotion`, and `Calendar`.
- Key columns used only for model joins are typically hidden. Currency and quantity columns in `Sales` and `Product` use explicit format strings.
- Generated date/local-date tables and their relationships should be kept in sync; do not rename or remove them casually.
- Many partition sources point to `C:\Users\owend\Documents\ContosoSalesV31_64bit.accdb`. This is machine-specific sample data configuration, not a portable repository path. When changing sources, preserve the local-source issue explicitly instead of silently replacing or committing credentials or personal paths.

## Report conventions

- Keep the report-to-model relationship via `definition.pbir`; it is a relative path to the sibling semantic model.
- PBIR report metadata uses `report.json`, `pages/pages.json`, and per-page JSON under `definition/pages/<PageName>/`.
- Treat `.platform` logical IDs and `.pbism`/`.pbir` schema metadata as generated integration metadata. Changes should be made in their native tool or by a deliberate PBIP migration.
- Local editor/cache settings under `.pbi/` are artifact-local state and should not be used as authoritative model or report definitions.
