# Data Warehouse y Análisis de Criminalidad en Chicago (2013–2017)

Diseño e implementación de un Data Warehouse en esquema estrella, proceso ETL automatizado en Python y tablero de Business Intelligence en Power BI para analizar incidentes delictivos reportados en la ciudad de Chicago.

## Origen de los datos

Los datos provienen del dataset público **Crimes in Chicago** (disponible en Kaggle), extraído del sistema CLEAR del Departamento de Policía de Chicago (CPD).

- **Volumen procesado:** 814.891 registros (0 filas descartadas).
- **Cobertura temporal:** diciembre de 2013 a enero de 2017.
- **Nota:** el archivo crudo no se incluye en el repositorio por su tamaño; puede descargarse directamente desde Kaggle para reproducir el proceso.

## Arquitectura y modelo dimensional

El Data Warehouse (`chicago_crimes_dw` en MySQL) se diseñó siguiendo la metodología HEFESTO con un **esquema en estrella** compuesto por una tabla de hechos y cuatro dimensiones:

- **`fact_crimenes`**: tabla de hechos (1 fila = 1 incidente). Incluye clave primaria subrogada (`id_crimen`), `case_number` como dimensión degenerada y medidas binarias (`arrest`, `domestic`).
- **`dim_tiempo`**: granularidad horaria (`fecha_hora`, fecha, año, trimestre, mes, día, día de la semana y hora).
- **`dim_geografia`**: distrito policial (`district`), distrito electoral (`ward`) y área comunitaria (`community_area` y `community_area_nombre`).
- **`dim_tipo_delito`**: categoría principal (`primary_type`), descripción, código IUCR, código FBI y clasificación derivada (`Index` / `Non-Index`).
- **`dim_ubicacion`**: descripción original del lugar (`location_description`) y agrupación analítica (`categoria_ubicacion`: Residencial, Comercial, Vía pública, Otro y No especificado).

![Modelo en Estrella](images/modelo_estrella.png)

## Proceso ETL y calidad de datos

El flujo implementado en `etl/ETL_Crimenes_Chicago.ipynb` (Python con `Pandas`, `NumPy` y `SQLAlchemy`) ejecuta:

1. **Extracción y diagnóstico:** inspección de tipos de datos, valores nulos, duplicados por `ID` y rangos de fechas.
2. **Limpieza y transformación:**
   - Corrección de escala en columnas geográficas (`district`, `ward` y `community_area` divididos por 10 para llevarlos a sus rangos reales).
   - Incorporación del catálogo oficial de las 77 áreas comunitarias de Chicago e imputación de registros sin geocodificar como `"Desconocido/Sin geocodificar"`.
   - Normalización de texto en `primary_type` (unificación de variantes como `"NON - CRIMINAL"` y `"NON-CRIMINAL"`).
   - Agrupación de 135 valores de ubicación en 5 categorías generales y reemplazo de nulos por `"No especificado"`.
   - Conversión de `arrest` y `domestic` a formato numérico binario (`0`/`1`) y derivación de `tipo_fbi` (`Index` para códigos `01`–`09`, `Non-Index` para `10` o superior).
3. **Carga y validación:** inserción ordenada en MySQL (dimensiones primero, hechos al final) y controles automáticos de integridad referencial y conteos contra el origen.

## Hallazgos principales

- **Volumen e indicadores globales:** sobre 814.891 incidentes, la tasa general de arresto fue del **24,65 %** (200.875 arrestos) y el **15,56 %** correspondió a incidentes domésticos (126.784 casos).
- **Delitos más frecuentes:** `THEFT` lideró con 182.627 registros, seguido por `BATTERY` con 150.655.
- **Brecha en tasas de arresto:** delitos detectados en flagrancia como `GAMBLING` (99,89 %), `NARCOTICS` (99,74 %) y `PROSTITUTION` (99,60 %) presentan tasas cercanas al 100 %, mientras que delitos contra la propiedad como `BURGLARY` (4,90 %) y `CRIMINAL DAMAGE` (6,31 %) registran las más bajas.
- **Estacionalidad y días de la semana:** se observa un patrón estacional marcado con mayor volumen en los meses cálidos (julio–agosto) frente a los fríos (enero–febrero), y un incremento claro de incidentes domésticos durante los fines de semana (sábado y domingo).
- **Limitación documentada del origen:** diciembre de 2013 (550 registros) y enero de 2017 (11.357 registros) corresponden a meses incompletos en la fuente original.

## Visualizaciones (Power BI)

![Evolución de crímenes](images/dashboard_1.png)

![Tasa de arresto por delito y distrito](images/dashboard_2.png)


## Estructura del repositorio

    chicago-crimes-dw/
    ├── README.md
    ├── sql/
    │   ├── modelo_logico.sql          # DDL de creación del esquema estrella en MySQL
    │   └── consultas_analiticas.sql   # Consultas SQL para responder preguntas de negocio
    ├── etl/
    │   └── ETL_Crimenes_Chicago.ipynb # Pipeline de extracción, transformación y carga
    ├── powerbi/
    │   └── Chicago_crimenes_graficos.pbix
    └── images/
        ├── modelo_estrella.png
        ├── dashboard_1.png
        └── dashboard_2.png

## Cómo ejecutar el proyecto

1. Ejecutar `sql/modelo_logico.sql` en MySQL para crear la base `chicago_crimes_dw` y sus tablas.
2. Descargar el dataset **Crimes in Chicago** desde Kaggle y ubicarlo junto al notebook.
3. Configurar la cadena de conexión a MySQL (`DB_URL`) en `etl/ETL_Crimenes_Chicago.ipynb` y ejecutar el notebook.
4. Correr las consultas de `sql/consultas_analiticas.sql` o conectar Power BI Desktop a la base cargada.

---

*Proyecto académico desarrollado en equipo para la materia Base de Datos Aplicada (Ingeniería en Informática).*