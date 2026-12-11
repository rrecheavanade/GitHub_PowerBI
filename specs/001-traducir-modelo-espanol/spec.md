# Traduccion integral del modelo al español

## User Scenarios & Testing

### User Story 1 - Consultar el modelo con nombres en español (Priority: P1)

Un usuario abre el modelo Contoso y encuentra en las vistas de campos nombres de tablas, columnas
y medidas comprensibles en español. Las relaciones, filtros y cálculos siguen funcionando igual,
pero la interacción ya no exige reconocer los nombres técnicos originales en inglés.

**Why this priority**: Es el beneficio principal: convertir el modelo completo en una experiencia
de consulta en español.

**Independent Test**: Abrir el modelo y comprobar que las tablas, columnas y medidas visibles usan
nombres en español y que una medida representa el mismo resultado que antes de la traducción.

**Acceptance Scenarios**:

1. **Given** el modelo abierto con datos cargados, **When** el usuario navega por el panel Datos,
   **Then** todas las tablas y columnas visibles muestran nombres en español.
2. **Given** una medida traducida, **When** se usa en un visual con filtros representativos,
   **Then** devuelve el mismo valor que la medida original en los mismos filtros.
3. **Given** una relación entre tablas, **When** se filtra una dimensión traducida,
   **Then** los resultados de las tablas relacionadas se siguen mostrando correctamente.

### User Story 2 - Comprender cada elemento del modelo (Priority: P2)

Un creador consulta las propiedades del modelo y encuentra descripciones en español para tablas,
columnas, medidas y relaciones que explican su significado empresarial.

**Why this priority**: Las descripciones hacen útil la traducción a usuarios que necesitan
distinguir métricas y atributos similares.

**Independent Test**: Revisar las propiedades de cada elemento traducido y comprobar que no quedan
descripciones en inglés ni descripciones vacías donde exista documentación aplicable.

**Acceptance Scenarios**:

1. **Given** una medida existente, **When** el creador abre su descripción,
   **Then** lee una explicación funcional en español.
2. **Given** una dimensión y sus columnas, **When** se revisan sus propiedades,
   **Then** cada elemento tiene una descripción en español clara y coherente.

### User Story 3 - Mantener el informe y la cultura coherentes (Priority: P3)

Un usuario abre el informe vinculado y visualiza los campos localizados sin referencias rotas,
junto a una cultura y formato regionales en español.

**Why this priority**: Evita que la traducción del modelo deje el informe o los formatos
contradictoriamente en inglés.

**Independent Test**: Recargar el PBIP y comprobar que el informe conserva su vínculo al modelo,
resuelve los campos traducidos y presenta formatos regionales esperados.

**Acceptance Scenarios**:

1. **Given** el informe existente, **When** se recarga después de la traducción,
   **Then** todos sus campos vinculados al modelo continúan resolviéndose.
2. **Given** el modelo localizado, **When** se abren fechas y valores numéricos,
   **Then** los formatos y nombres regionales están configurados en español.

## Edge Cases

- Los nombres originales pueden contener abreviaturas o términos técnicos cuya traducción no sea
  inequívoca; se deben conservar significados empresariales claros y documentar cualquier término
  técnico necesario.
- Las columnas usadas por relaciones pueden cambiar de nombre visible sin cambiar su identidad
  técnica ni el vínculo entre tablas.
- Las tablas locales generadas para jerarquías de fechas pueden quedar fuera del contenido
  empresarial visible y no deben mostrarse como dimensiones independientes en los resultados.
- Las medidas cuyo nombre incluye una expresión técnica deben seguir la convención española del
  proyecto sin duplicar nombres ni romper referencias existentes.
- Los datos, particiones y valores almacenados no deben modificarse por el cambio de idioma.

## Requirements

### Functional Requirements

- **FR-001**: El modelo MUST presentar nombres en español para todas las tablas visibles
  actualmente expuestas a usuarios.
- **FR-002**: El modelo MUST presentar nombres en español para todas las columnas visibles
  actualmente expuestas a usuarios.
- **FR-003**: El modelo MUST presentar nombres en español para todas las medidas, incluidos los
  nombres visibles y las descripciones de las medidas.
- **FR-004**: El modelo MUST incluir una descripción en español para cada tabla, columna y medida
  que tenga significado empresarial o que no sea evidentemente derivada de su nombre.
- **FR-005**: Las referencias técnicas de origen, como `sourceColumn`, las claves técnicas y las
  particiones MUST mantenerse alineadas con los datos existentes salvo que el requisito obligue
  explícitamente a renombrarlas.
- **FR-006**: Todas las relaciones MUST seguir resolviendo las mismas claves después de aplicar
  los nombres visibles en español.
- **FR-007**: Las expresiones DAX de las medidas MUST mantenerse funcionalmente equivalentes y
  actualizar cualquier referencia solo para reflejar el nombre localizado correspondiente.
- **FR-008**: El informe existente MUST mantener su vínculo relativo con el modelo hermano y
  actualizar sus bindings solo cuando sea necesario para resolver nombres traducidos.
- **FR-009**: El modelo MUST configurar una cultura de usuario en español sin modificar los
  valores almacenados ni los metadatos técnicos ajenos al idioma.
- **FR-010**: Las carpetas de medidas, jerarquías y grupos de cálculo existentes MUST mantener su
  propósito funcional y quedar organizados coherentemente en español.
- **FR-011**: Los elementos ocultos usados únicamente como claves técnicas SHOULD permanecer ocultos
  y no deben convertirse en elementos visibles de la experiencia de consulta.

## Key Entities

- **Tabla traducida** *(existing)*: Representa una entidad del modelo, como ventas, calendario,
  producto o tienda, con nombre visible y descripción en español.
- **Columna traducida** *(existing)*: Representa un atributo expuesto por una tabla, con nombre
  visible y descripción en español, conservando su tipo y origen técnico.
- **Medida traducida** *(existing)*: Representa un cálculo empresarial expuesto en el modelo, con
  nombre visible, comentario, descripción y expresión DAX equivalente.
- **Relación** *(existing)*: Vincula tablas mediante claves técnicas; no representa datos y debe
  conservar cardinalidad y filtrado.
- **Cultura de modelo** *(existing)*: Define el idioma y los formatos regionales usados por la
  experiencia de usuario.
- **Informe PBIR** *(existing)*: Contiene visuales que pueden referenciar tablas, columnas y
  medidas; debe mantener su vínculo al modelo hermano.

## Success Criteria

### Measurable Outcomes

- **SC-001**: El 100 % de las tablas, columnas visibles y medidas existentes tienen nombres
  visibles y descripciones en español cuando corresponda.
- **SC-002**: Las relaciones existentes conservan la cardinalidad y el sentido de filtrado
  anteriores al cambio, con cero relaciones rotas.
- **SC-003**: En una comparación representativa de al menos diez contextos por dimensión y filtro,
  las medidas modificadas producen los mismos resultados que sus versiones originales dentro de
  tolerancia cero.
- **SC-004**: La recarga de escritorio/TMDL resuelve el 100 % de las tablas, columnas y expresiones
  modificadas sin errores de nombre.
- **SC-005**: El informe se vuelve a cargar con el modelo hermano y conserva el vínculo relativo
  definido por `definition.pbir`, sin campos huérfanos añadidos por la traducción.

## Non-goals

- Traducir los valores almacenados de datos o los nombres físicos de columnas en los sistemas
  fuente.
- Reemplazar o eliminar relaciones, particiones, medidas y visuales por alternativas distintas.
- Publicar el modelo o el informe en Fabric.
- Cambiar la lógica empresarial, las reglas de seguridad, las cardinalidades o los cálculos fuera
  de las actualizaciones necesarias para resolver nombres traducidos.

## Change-level rules

- Debe preservarse el comportamiento del modelo y del informe, salvo nombres y descripciones.
- Debe conservarse el modelo import y la compatibilidad del proyecto.
- No debe utilizarse un cambio masivo de archivos, metadatos de línea o relaciones sin verificar
  cada elemento afectado.
- Los nombres técnicos de origen deben mantenerse separados de los nombres visibles en español
  donde el formato TMDL lo permita.

## Verification plan

1. Inventariar todas las tablas, columnas visibles, medidas y descripciones del modelo antes del
   cambio.
2. Comparar el inventario localizado con el original y comprobar cobertura completa.
3. Ejecutar las consultas DAX representativas contra el modelo antes y después del cambio.
4. Cargar el PBIP y verificar relaciones, recarga, vínculos del informe y ausencia de nombres
   huérfanos.
5. Documentar cualquier comprobación bloqueada por Power BI Desktop, el archivo Access local o el
   acceso a Fabric.

## Assumptions

- Las traducciones serán nombres de usuario y descripciones en español; los identificadores físicos
  internos y los `sourceColumn` pueden conservar sus nombres técnicos para no alterar la ingesta.
- Los nombres de medidas seguirán comenzando por su agregación o función en la convención existente
  y terminarán en descriptores comprensibles en español.
- La cultura objetivo será española; los formatos monetarios seguirán usando el símbolo y precisión
  existentes salvo que una revisión posterior de formatos indique otro requisito.
- Las descripciones de claves técnicas ocultas no necesitan texto visible si su único propósito es
  mantener relaciones o jerarquías.

## Verbatim Constraints

El directorio de trabajo es `Contoso Sales Sample for Power BI Desktop.SemanticModel/` y el informe
mantiene el vínculo relativo `../Contoso Sales Sample for Power BI Desktop.SemanticModel`.
