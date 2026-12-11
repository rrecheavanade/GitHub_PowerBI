## 2026-12-10 - Optimizaciones aplicadas y pruebas mediante MCP

- **Solicitud:** modificar DAX-Reviewer para aplicar las optimizaciones solicitadas y probarlas con el MCP Power BI Authoring existente, sin AOM/ADOMD.NET.
- **Plan y proceso:** revisar las instrucciones del agente y del repositorio y la documentacion de pruebas; sustituir el flujo obligatorio del runner por consultas MCP con expresiones originales y candidatas de ambito de consulta; exigir persistencia y revision del TMDL.
- **Fallos cometidos:** ninguno en esta solicitud.
- **Cambios respecto al plan:** ninguno. Se mantuvo el runner existente documentado como legado de uso manual, no como herramienta del agente.
- **Resultado:** actualizados `.github/agents/DAX-Reviewer.agent.md`, `.github/copilot-instructions.md` y `.github/tests/README.md`. La falta de mediciones no bloquea cambios semanticamente justificados; las discrepancias conocidas, denegaciones y bloqueos reales se comunican sin eludirlos. Las pruebas deben usar contextos pequenos representativos, comprobar BLANK y evitar resultados truncados y reintentos prolongados.
- **Validacion y limites:** revision del diff y busqueda de instrucciones contradictorias; `git diff --check` sin errores antes de este registro. Cambios solo de instrucciones/documentacion: no se ejecuto DAX ni se verifico la recarga de las instrucciones en una nueva sesion. No se modifico ninguna medida ni el manifiesto no versionado preexistente de Sales from Hell.

## 2026-12-10 - Optimizacion aplicada de Sales from Hell

- **Solicitud:** optimizar y aplicar la medida Sales from Hell.
- **Plan y proceso:** leer la medida, relaciones y convenciones; buscar dependencias/colisiones; conservar el original y aplicar una transformacion conservadora. Se sustituyo la suma iterada interior por SUM con el mismo FILTER(ALL(Sales), ...), y se capturaron MAX de fecha/producto en variables dentro del CALCULATE exterior, tras su transicion de contexto. Se conservaron CROSSJOIN, igualdad no estricta, filtros originales, formato, carpeta y lineageTag.
- **Fallos cometidos:** ninguno en esta solicitud; no se ejecutaron conexiones alternativas ni se reutilizaron resultados de otra candidata como evidencia.
- **Cambios respecto al plan:** no hubo validacion dinamica porque esta sesion no expone herramientas powerbi-authoring ni busqueda de herramientas. Se aplico la contingencia de revision estatica, sin afirmar equivalencia ejecutada ni mejora de rendimiento.
- **Resultado:** modificada la medida en `Contoso Sales Sample for Power BI Desktop.SemanticModel/definition/tables/Medidas.tmdl`; renombrada a `medida_ventas_sum_sales_amount`, tabla `Medidas`, conservando `Medida\Ventas`. No se encontraron dependencias internas que actualizar ni colisiones. Revision de nombres realizada manualmente en el rol DAX-Reviewer. Actualizado el manifiesto existente `.github/tests/sales-from-hell-optimization.json` con original y candidata guardada.
- **Validacion y limites:** `git diff --check` sin errores. Comprobaciones estaticas satisfactorias de JSON, preservacion del original frente a HEAD y coincidencia de candidata/TMDL ignorando solo sangria y lineas vacias; medida unica y una referencia a Medidas. Pendientes las consultas MCP agrupadas, total y filtros multiples, BLANK/RLS y Server Timings. No se recargo ni modifico el modelo de Desktop.

## 2026-12-10 - Comprobacion de disponibilidad de powerbi-modeling-mcp

- **Solicitud:** probar ahora el MCP powerbi-modeling-mcp.
- **Plan y proceso:** comprobar las herramientas expuestas en esta sesion para intentar conectar mediante el MCP solicitado.
- **Fallos cometidos:** ninguno; no se simularon llamadas ni se utilizaron conexiones alternativas.
- **Cambios respecto al plan:** no fue posible iniciar la conexion: no hay herramientas powerbi-modeling-mcp ni una herramienta de descubrimiento expuestas en esta sesion.
- **Resultado:** prueba bloqueada por disponibilidad de herramientas; no se determino el estado real del servidor MCP ni se modifico el modelo.
- **Validacion y limites:** no se ejecuto ninguna llamada MCP, consulta DAX ni medicion. Comprobar que el servidor este iniciado y habilitado para el agente y abrir una nueva sesion para volver a intentar.

## 2026-12-10 - Verificacion de disponibilidad de powerbi-modeling-mcp

- **Solicitud:** confirmar si esta disponible el MCP powerbi-modeling-mcp.
- **Plan y proceso:** descubrir sus herramientas y consultar conexiones e instancias locales.
- **Fallos cometidos:** ninguno.
- **Cambios respecto al plan:** ninguno.
- **Resultado:** el MCP esta disponible y respondio. `ListConnections` devolvio cero conexiones activas; `ListLocalInstances` encontro Power BI Desktop con el proyecto Contoso Sales Sample for Power BI Desktop abierto.
- **Validacion y limites:** se verifico disponibilidad del servidor y una instancia local, pero no se establecio una conexion ni se ejecutaron consultas DAX.

## 2026-12-10 - Optimizacion MCP de Sales from Hell

- **Solicitud:** optimizar la medida Sales from Hell.
- **Plan y proceso:** leer la memoria y comprobar cambios previos; conectar al modelo local abierto; inspeccionar medida, esquema, relaciones y grupos de calculo; comparar expresiones originales y candidatas con `DEFINE MEASURE`; guardar la mejor candidata en TMDL y revisar que coincida con la expresion probada.
- **Fallos cometidos:** el primer intento de conexion con `InitialCatalog` no encontro el modelo; se conecto a la instancia local sin ese catalogo. Una consulta de total tuvo un parentesis sin cerrar; se corrigio y la consulta completa ejecuto correctamente.
- **Cambios respecto al plan:** ya habia una candidata estaticamente optimizada en el TMDL; se comparo y despues se sustituyo por una alternativa de filtros booleanos directos. No se modifico el modelo abierto en Desktop.
- **Resultado:** `Medidas.tmdl` ahora reemplaza `FILTER(ALL('Sales'), ...)` por `REMOVEFILTERS('Sales')` y predicados directos sobre DateKey y ProductKey, conservando el SUMX sobre combinaciones fecha-producto. Se actualizo el manifiesto `.github/tests/sales-from-hell-optimization.json`. Se conserva el nombre ya normalizado `medida_ventas_sum_sales_amount`, tabla `Medidas` y carpeta `Medida\\Ventas`.
- **Validacion:** MCP comparo la expresion original y la candidata con tolerancia cero: 64/64 grupos por ano, categoria y canal coincidentes; diferencia maxima 0; sin discrepancias BLANK/cero. Total del contexto filtrado por fechas 2011-01-01 y 2012-01-01 y productos 1 y 2: 431.9175 en ambas. En el mismo contexto, las ejecuciones MCP con cache SE vacia dieron 820/892 ms para la original y 35/38 ms para la candidata; no hubo cache hits. `git diff --check` paso, el JSON parsea y el DAX del TMDL coincide con el candidato del manifiesto.
- **Limites:** fechas y productos se descubrieron en el modelo; no se midio el total sin filtros por el gran CROSSJOIN de la medida. Desktop conserva cargada la medida original; las pruebas se hicieron con definiciones literales de ambito de consulta y queda pendiente recargar el PBIP para comprobar la version persistida en Desktop.