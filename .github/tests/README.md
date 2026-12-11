# Pruebas de optimización de medidas DAX

## Flujo del agente: Power BI Authoring MCP

El agente debe aplicar las optimizaciones al TMDL del repositorio y comprobarlas mediante las herramientas existentes de `powerbi-modeling-mcp/*`. No debe ejecutar el runner PowerShell/ADOMD.NET descrito más abajo, buscar DLL/puertos ni instalar clientes para sustituir al MCP.

1. Conservar la expresión original exacta y preparar una candidata que mantenga la lógica de negocio.
2. Descubrir y conectar al modelo local `Contoso Sales Sample for Power BI Desktop` mediante MCP; verificar esquema y dependencias. Sin Desktop, los archivos del modelo permiten revisión de metadatos, no consultas sobre datos.
3. Ejecutar mediante MCP una consulta con ambas expresiones literales en `DEFINE MEASURE` y compararlas con `SUMMARIZECOLUMNS`. Las medidas definidas en la consulta no alteran el modelo persistido ni requieren recargar Desktop.
4. Usar idénticos filtros, dimensiones e identidad/RLS para ambas expresiones. Comprobar total general, agrupación por dimensión y varias fechas/productos con filtros relevantes. Descubrir valores existentes primero, empezando por contextos acotados para evitar el coste de la medida original sobre todo el modelo.
5. Comparar valores y BLANK por grupo; informar número de grupos, coincidencias, diferencia máxima y tolerancias (cero por defecto). Para resultados grandes, calcular el resumen en DAX en vez de descargar o truncar todos los grupos. Cero grupos, truncamiento, errores o timeout no son un PASS. Ajustar el contexto una vez si es necesario, sin encadenar reintentos.
6. Corregir discrepancias antes de aplicar. Guardar la candidata equivalente en TMDL, actualizar dependencias seguras y revisar que la expresión guardada coincide con la probada. No declarar validada la medida persistida en Desktop hasta recargar el PBIP y comprobarla allí.
7. Medir rendimiento solo con trazas/Server Timings equivalentes expuestos por el MCP, cuando estén disponibles. Su ausencia no bloquea la aplicación; informar `No medido`, sin interpretar la latencia de la llamada como tiempo del motor.

Si el MCP falla o no está disponible, informar el error, revisar estáticamente y aplicar solo una transformación cuya conservación de lógica pueda justificarse; dejar la validación dinámica pendiente. No aplicar diferencias conocidas no autorizadas ni eludir denegaciones. Si no existe una transformación segura o no se puede escribir, declarar el bloqueo, no una optimización completada.

### Forma de la consulta comparativa

Este ejemplo ilustra la comparación, no una recomendación de optimización para una medida concreta. Sustituir las dos expresiones por la original exacta y la candidata, y adaptar dimensiones/filtros al caso:

```dax
DEFINE
    MEASURE 'Medidas'[__review_baseline] =
        SUMX(Sales, Sales[SalesAmount])
    MEASURE 'Medidas'[__review_candidate] =
        SUM(Sales[SalesAmount])
EVALUATE
SUMMARIZECOLUMNS(
    'Calendar'[Year],
    "__Baseline", [__review_baseline],
    "__Candidate", [__review_candidate]
)
```

Los nombres temporales no deben colisionar con medidas existentes. Para el total, ejecutar la misma comparación sin columnas de agrupación. Conservar consultas y resultados en el contexto de la tarea; un manifiesto JSON no es un requisito del flujo MCP.

## Runner legado: ejecución manual

Las secciones siguientes documentan el runner existente para su uso manual explícito; no son pasos del agente. Este ejecutor compara las expresiones DAX originales y propuestas sobre el mismo modelo semántico de Power BI, las mismas dimensiones de agrupación y las mismas expresiones de tabla de filtros. Comprueba la equivalencia de valores en todos los grupos devueltos e informa de la latencia mediana observada por el cliente para cada expresión.

## Preparar un caso

Copie `measure-optimization.example.json` y sustituya sus expresiones por:

- `baselineExpression`: la expresión DAX exacta anterior a la optimización.
- `optimizedExpression`: la expresión propuesta.
- `dimensions`: las mismas columnas visibles de dimensiones utilizadas para evaluar la medida (incluya todas las columnas de agrupación relevantes para la solicitud).
- `filters`: expresiones de tabla DAX que se aplican de manera idéntica a ambas versiones, como `TREATAS(...)`. Utilice una matriz vacía únicamente cuando no sea necesario aplicar ningún filtro explícito.
- `absoluteTolerance` y `relativeTolerance`: la diferencia numérica aceptada. Mantenga ambos valores en cero, salvo que la definición de negocio requiera una tolerancia de redondeo documentada.

Las expresiones se evalúan como medidas temporales; el script no modifica el PBIP ni el modelo de Desktop. La propiedad `measure` identifica la medida de producción del informe.

El caso incluido demuestra una forma ejecutable, pero no recomienda sustituir `SUM` por `SUMX`. Adáptelo a la optimización concreta que se vaya a evaluar.

## Validar el manifiesto

Desde la raíz del repositorio, ejecute:

```powershell
.\.github\tests\Invoke-MeasureOptimizationTests.ps1 `
  -CaseFile .github\tests\measure-optimization.example.json `
  -ValidateOnly
```

Esto comprueba el contrato JSON sin requerir Power BI Desktop ni ADOMD.NET.

## Comprobación rápida de equivalencia

Use `-Quick` para ejecutar únicamente la consulta comparativa agrupada, que evalúa conjuntamente las expresiones original y optimizada. Omite las consultas independientes de calentamiento y medición de tiempos, por lo que realiza una consulta DAX por caso e informa de los tiempos de rendimiento como **not measured**.

```powershell
.\.github\tests\Invoke-MeasureOptimizationTests.ps1 `
  -CaseFile .github\tests\my-optimization.json `
  -Server 'localhost:PORT' `
  -Database 'MODEL_CATALOG' `
  -AdomdDllPath 'C:\path\to\Microsoft.AnalysisServices.AdomdClient.dll' `
  -Quick `
  -ReportPath .github\tests\results\my-optimization-quick.md
```

El modo rápido sigue requiriendo un modelo de Power BI Desktop conectado y ADOMD.NET. Está pensado para realizar comprobaciones funcionales rápidas durante iteraciones; no puede utilizarse para afirmar una mejora de rendimiento. El informe incluye las dimensiones de agrupación y los filtros utilizados.

## Ejecutar contra Power BI Desktop

Requisitos previos:

1. Abra el PBIP en Power BI Desktop y asegúrese de que el modelo semántico esté cargado y actualizado.
2. Obtenga el endpoint local del servidor de Analysis Services y la base de datos/catálogo de ese modelo de Desktop.
3. Utilice un ensamblado cliente de Microsoft ADOMD.NET instalado (`Microsoft.AnalysisServices.AdomdClient.dll`).

Ejecute el harness con el endpoint local:

```powershell
.\.github\tests\Invoke-MeasureOptimizationTests.ps1 `
  -CaseFile .github\tests\my-optimization.json `
  -Server 'localhost:PORT' `
  -Database 'MODEL_CATALOG' `
  -AdomdDllPath 'C:\path\to\Microsoft.AnalysisServices.AdomdClient.dll' `
  -WarmupCount 1 `
  -RepeatCount 5 `
  -ReportPath .github\tests\results\my-optimization.md
```

El usuario que ejecuta el script debe tener acceso local al modelo de Desktop. La conexión utiliza seguridad integrada de Windows; las credenciales no se almacenan en el manifiesto ni en el informe. No utilice un modelo o workspace remoto salvo que el usuario lo haya autorizado expresamente.

## Interpretar el resultado

- `PASS` significa que todos los grupos de salida originales y optimizados coincidieron dentro de la tolerancia configurada. Un error de consulta, un grupo ausente o diferente, una discrepancia de valores BLANK o una diferencia de valores es un fallo.
- Un caso que no devuelve ningún grupo falla explícitamente; elija un contexto de filtro que produzca al menos un resultado comparable.
- La consulta comparativa calcula ambas expresiones en una única consulta `SUMMARIZECOLUMNS` con las mismas dimensiones y filtros. Después se utilizan consultas separadas y alternadas para medir el tiempo, con calentamiento y ejecuciones repetidas; el informe muestra la mediana del tiempo transcurrido observado por el cliente.
- El modo rápido realiza únicamente la consulta comparativa. Los campos de tiempo originales y optimizados se marcan explícitamente como `not measured`; use el modo normal cuando se requieran mediciones de latencia.
- La latencia del cliente incluye la sobrecarga de consulta y transferencia de resultados, y puede verse afectada por el estado de caché, la carga de Desktop y las condiciones de red o del equipo anfitrión. Es únicamente evidencia complementaria. Utilice Power BI Server Timings (por ejemplo, mediante las herramientas de trazas del MCP de autoría local o DAX Studio) para afirmar una mejora de rendimiento del Formula Engine o Storage Engine.
- Si Desktop, un endpoint local o ADOMD.NET no están disponibles, informe de que las comprobaciones de valores y rendimiento **no se ejecutaron**, no que superaron la prueba. No sustituya la inspección estática por una ejecución real.

El script termina con código `1` cuando falla la equivalencia de salida y genera una excepción ante errores de conexión, consulta o configuración. Una salida correcta del proceso no demuestra por sí sola una mejora de rendimiento.
