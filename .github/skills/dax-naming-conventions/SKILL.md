---
name: dax-naming-conventions
description: Crea, normaliza y documenta convenciones de nombres DAX para medidas de Power BI usando estilo snake_case, incluyendo el tipo de agregacion y la carpeta de organizacion.
---

# Convencion de nombres DAX

## Objetivo

Crea convenciones de nombres para medidas DAX de forma consistente y mantenible.

Esta skill aplica estas reglas:

- Usa siempre `snake_case` en minusculas.
- Separa las palabras unicamente con guiones bajos.
- No uses espacios, guiones medios, abreviaturas ambiguas ni caracteres especiales.
- El nombre debe empezar por la carpeta de visualizacion normalizada, seguida por el tipo de agregacion.
- Finaliza con un descriptor semantico breve y claro.
- Todas las medidas nuevas pertenecen a la tabla del modelo llamada exactamente `Medidas`.
- Si una medida ya pertenece a una carpeta, conserva su `displayFolder`; no la muevas a `Medida` solo para cumplir la convencion.

## Formato obligatorio

```text
<carpeta>_<agregacion>_<descriptor>
```

Ejemplos:

```text
medida_sum_unit_cost
medida_avg_return_quantity
sales_count_active_promotions
medida_distinct_count_unique_customers
sales_ratio_gross_margin
sales_growth_yoy
```

La raiz debe reflejar la carpeta real de la medida, y el segmento siguiente debe reflejar una agregacion identificable.

La ubicacion sigue estas reglas:

- Tabla del modelo: `Medidas`.
- Si se modifica una medida existente, conserva exactamente su carpeta `displayFolder`.
- Si se crea una medida y no hay una carpeta existente o solicitada que corresponda, usa `Medida` como carpeta predeterminada.

No crees medidas en tablas de hechos o dimensiones. No cambies la carpeta existente solo para normalizar su nombre.

Antes de editar TMDL, comprueba si `Medidas` ya existe. Si existe, reutilizala. Comprueba tambien la carpeta `displayFolder` de la medida objetivo y conservala. Si se necesita una nueva tabla:

1. Crea `definition/tables/Medidas.tmdl`.
2. Anade `ref table Medidas` una sola vez a `definition/model.tmdl`.
3. Define una particion valida. Para una tabla solo de medidas, usa una columna auxiliar oculta si el modelo necesita una columna materializada.
4. Asigna la carpeta solicitada o correspondiente a la medida; si no se indico ninguna, usa `displayFolder: Medida`.

Ejemplo minimo de tabla TMDL nueva para medidas:

```tmdl
table Medidas

    column Placeholder
        dataType: int64
        isHidden
        formatString: 0
        summarizeBy: none
        sourceColumn: [Placeholder]

    measure medida_sum_unit_cost =
            // Suma el coste unitario respetando el contexto de filtros actual.
            SUM(Sales[UnitCost])
        displayFolder: Medida

    partition Medidas = calculated
        mode: import
        source = ROW("Placeholder", 0)
```

Adapta el formato de la expresion y las propiedades a los patrones TMDL del proyecto. No dupliques la tabla ni la medida si ya existen.

## Formato en TMDL

El nombre debe corresponder al `displayFolder` elegido. Por ejemplo, si la carpeta existente es `Sales`, usa el prefijo `sales_` y conserva `displayFolder: Sales`:

measure sales_sum_total_cost =
		// Suma el coste total respetando el contexto de filtros actual.
		SUM(Sales[TotalCost]) 
	displayFolder: Sales

Conserva el formato TMDL del proyecto para el nombre, comentario, expresion y carpeta de visualizacion.

## Agregaciones admitidas

Usa el termino mas preciso disponible:

| Agregacion | Prefijo |
|---|---|
| Suma | `sum` |
| Promedio | `avg` |
| Conteo | `count` |
| Conteo distinto | `distinct_count` |
| Valor minimo | `min` |
| Valor maximo | `max` |
| Ratio o proporcion | `ratio` |
| Porcentaje | `pct` |
| Crecimiento o variacion | `growth` |
| Variacion ano sobre ano | `yoy` |
| Medida sin agregacion simple | `calc` |

La agregacion debe representar la operacion o el significado principal de la medida. No elijas `sum` por defecto si la medida calcula un promedio, ratio, conteo distinto o una variacion.

Para una medida que combina varias agregaciones o no tiene una agregacion dominante, usa `calc` y documenta el motivo.

## Normalizacion de la carpeta

Conserva el valor original de `displayFolder`. Para formar el prefijo del nombre, convierte el nombre de la carpeta a `snake_case` sin modificar la carpeta en el modelo. Por ejemplo, `Sales` produce `sales_` y `Medida` produce `medida_`. Para rutas jerarquicas, normaliza cada segmento y unelos con guiones bajos; conserva en TMDL la ruta y sus separadores originales.

Si no existe una carpeta que corresponda a la medida y no se especifica otra, usa `Medida`, cuyo prefijo es `medida_`.

## Descriptor

El descriptor debe ser:

- Semantico y especifico.
- Diferente del nombre de la agregacion.
- Diferente del prefijo de carpeta y del tipo de agregacion.
- Legible sin abreviaturas ambiguas.
- Singular o plural segun el concepto.

Evita:

```text
medida_sum_medida
medida_count_count
medida_calc_calculation
sales_sum_sales
```

## Aplicacion

Cuando el usuario proporcione una medida o solicite crear una convencion:

1. Identifica su tipo de agregacion principal.
2. Usa la tabla `Medidas`. Conserva la carpeta existente de la medida; si no hay carpeta aplicable, usa una solicitada o la predeterminada `Medida`.
3. Identifica el concepto de negocio que calcula.
4. Construye el nombre usando `<carpeta_normalizada>_<agregacion>_<descriptor>`.
5. Comprueba que el prefijo de carpeta corresponda a `displayFolder`, normalizado a `snake_case`.
6. Comprueba que no haya abreviaturas ambiguas ni segmentos redundantes.
7. Verifica la referencia `ref table Medidas` en `model.tmdl`, el nombre y la carpeta `displayFolder` de la medida.

No cambies la logica DAX solo para adaptar el nombre.

## Revision con DAX-Reviewer

Para decisiones de naming conventions, delega la revision al agente `DAX-Reviewer`.

La revision debe comprobar:

- Que el prefijo corresponde a la carpeta y el segmento siguiente a la agregacion real.
- Que la medida esta en la tabla `Medidas`.
- Que conserva su carpeta `displayFolder` existente y que el prefijo del nombre coincide con esa carpeta normalizada.
- Que el descriptor no altera ni confunde la semantica de la medida.
- Que el nombre mantiene consistencia con las demas medidas del proyecto.
- Que no existen convenciones locales incompatibles.

Si el agente no puede lanzarse o no esta disponible, realiza la revision manual y indicalo claramente.

## Formato de salida

Cuando la tarea sea crear o corregir nombres, devuelve:

```text
Nombre: <nombre>
Agregacion: <agregacion>
Carpeta: <carpeta_original>
Descriptor: <descriptor>
Justificacion: <explicacion breve>
```

Para revisiones mas amplias, incluye una lista de los nombres propuestos y sus razones. No borres ni renombrar medidas del modelo sin indicar el impacto y sin una confirmacion explicita del usuario.
