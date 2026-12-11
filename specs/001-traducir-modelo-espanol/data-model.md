# Data Model

This change does not alter stored entities or relationships. It adds presentation metadata to the
existing semantic model.

## Localized Semantic Object

**Fields**:

- Technical identifier: existing TMDL name, key or lineage tag.
- Visible name: Spanish label displayed to users.
- Description: Spanish explanation of business meaning.
- Object type: table, column or measure.
- Source origin: existing `sourceColumn`, expression or generated hierarchy.
- Visibility: hidden or visible.

**Validation rules**:

- Technical identifiers MUST remain unique.
- Visible names MUST be unique within their applicable field panel scope.
- Visible names MUST not be empty.
- Hidden technical keys MUST remain hidden.
- Existing data types, formats, expressions and sources MUST remain unchanged.

## Existing Entities

The implementation inventory covers these existing tables:

- `Channel`
- `Sales`
- `Stores`
- `Promotion`
- `ProductSubcategory`
- `ProductCategory`
- `Product`
- `Geography`
- `Calendar`
- `Medidas`
- Generated date tables and template tables

Relationships are existing edges; localization must not change `fromColumn`, `toColumn`,
cardinality behavior or cross-filtering behavior.

## State

No state transition is introduced. Each object moves from English-only or undocumented presentation
state to localized state. Stored values and import partitions are unchanged.

## Spanish Naming and Description Map

### Table captions

- `Channel` -> Canal
- `Sales` -> Ventas
- `Stores` -> Tiendas
- `Promotion` -> Promociones
- `ProductSubcategory` -> Subcategorías de producto
- `ProductCategory` -> Categorías de producto
- `Product` -> Productos
- `Geography` -> Geografía
- `Calendar` -> Calendario
- `Medidas` -> Medidas

### Business-facing column captions

Sales uses: `UnitCost` Coste unitario, `UnitPrice` Precio unitario,
`SalesQuantity` Cantidad vendida, `ReturnQuantity` Cantidad devuelta,
`ReturnAmount` Importe devuelto, `DiscountQuantity` Cantidad con descuento,
`DiscountAmount` Importe del descuento, `TotalCost` Coste total,
`SalesAmount` Importe de ventas.

Stores uses: `StoreType` Tipo de tienda, `StoreName` Nombre de tienda, `Status` Estado,
`CloseReason` Motivo de cierre, `EmployeeCount` Número de empleados,
`SellingAreaSize` Superficie de venta.

Promotion uses: `PromotionLabel` Etiqueta de promoción,
`PromotionName` Nombre de promoción, `DiscountPercent` Porcentaje de descuento,
`StartDate` Fecha de inicio, `EndDate` Fecha de fin.

Product uses: `ProductName` Nombre de producto,
`ProductDescription` Descripción del producto, `Manufacturer` Fabricante,
`BrandName` Marca, `ClassName` Clase, `UnitCost` Coste unitario,
`UnitPrice` Precio unitario.

Geography uses: `GeographyType` Tipo geográfico,
`ContinentName` Nombre del continente, `RegionCountryName` Región o país.

Calendar uses: `MonthName` Nombre del mes,
`DayOfWeekName` Nombre del día de la semana, `Year` Año,
`QuarterOfYear` Trimestre del año, `MonthOfYear` Mes del año,
`DayOfMonth` Día del mes.

### Measure captions

The 21 measures retain their technical names and `Medida` display folder. Their Spanish captions
are recorded in `.../definition/cultures/es-ES.tmdl`.
