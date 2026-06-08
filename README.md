# 📊 Meli Analytics 2026

## Descripción

Meli Analytics 2026 es un proyecto de Data Analytics enfocado en el análisis exploratorio de publicaciones y ventas dentro de un marketplace inspirado en Mercado Libre.

El objetivo principal fue transformar datos comerciales en información útil mediante visualizaciones interactivas, indicadores clave de rendimiento (KPIs) y hallazgos ejecutivos que permitan comprender el comportamiento de distintas categorías, marcas y regiones.

-----

## Objetivos del análisis

- Analizar el desempeño comercial de distintas categorías.
- Identificar las marcas con mayor volumen de ventas.
- Comparar precios promedio entre segmentos.
- Evaluar la distribución geográfica de publicaciones y ventas.
- Analizar la presencia de envío gratuito como estrategia comercial.
- Comunicar hallazgos mediante visualizaciones claras e interactivas.

-----

## Tecnologías utilizadas

|Herramienta      |Uso                                             |
|-----------------|------------------------------------------------|
|Python + Pandas  |Extracción, limpieza y transformación de datos  |
|Chart.js         |Visualizaciones interactivas en el dashboard web|
|Power BI         |Dashboard estático con análisis exploratorio    |
|HTML5 / CSS3 / JS|Dashboard web interactivo y responsive          |
|SQL              |Modelado relacional y queries analíticos        |

-----

## Estructura del proyecto

```
meli-analytics/
│
├── index.html                  # Dashboard web interactivo principal
├── styles.css                  # Estilos del dashboard
├── script.js                   # Lógica y gráficos (Chart.js)
├── meli_extractor.py           # Pipeline de datos (carga, limpieza, EDA, export)
├── meli_schema.sql             # Modelo relacional SQL + queries analíticos
├── meli-dashboard.pbix         # Dashboard Power BI
├── pipeline.log                # Log de ejecuciones del pipeline
├── README.md                   # Este archivo
│
├── assets/
│   └── logo                    # Logo del proyecto
│
└── data/
    ├── meli_celulares_2026.csv
    ├── meli_notebooks_2026.csv
    └── meli_marketplace_completo_2026.csv
```

-----

## Estructura del dashboard

### Inicio

Página de bienvenida con KPIs generales del marketplace completo.

### Marketplace

Análisis general del ecosistema comercial:

- Ventas por categoría
- Precio promedio por categoría
- Publicaciones por provincia
- Porcentaje de envío gratuito

### Celulares

Análisis específico del segmento de smartphones:

- Ventas por marca
- Precio promedio por marca
- Ventas por provincia
- Envío gratuito

### Notebooks

Análisis específico del segmento de computadoras portátiles:

- Ventas por marca
- Precio promedio por marca
- Ventas por provincia
- Envío gratuito

### Conclusiones

Síntesis de hallazgos generales del análisis.

-----

## Principales hallazgos

### Marketplace

- Salud presenta el mayor volumen de ventas.
- Notebooks registra el precio promedio más elevado.
- Alimentos representa la categoría más accesible.
- Buenos Aires concentra la mayor cantidad de publicaciones.

### Celulares

- Samsung lidera el volumen de ventas.
- Apple presenta el precio promedio más alto.
- TCL se posiciona como la alternativa más económica.
- Buenos Aires lidera ampliamente la actividad comercial.

### Notebooks

- Acer encabeza las ventas del segmento.
- Apple mantiene el mayor precio promedio.
- Existe una marcada diferencia entre segmentos premium y económicos.
- Buenos Aires concentra el mayor volumen comercial.

-----

## Conclusiones generales

El análisis evidencia una fuerte concentración de actividad comercial en Buenos Aires, tanto en volumen de ventas como en cantidad de publicaciones.

Las categorías tecnológicas presentan los precios promedio más elevados del marketplace, mientras que las categorías de consumo cotidiano muestran una mayor accesibilidad para los usuarios.

Además, el envío gratuito aparece como una estrategia ampliamente utilizada en todas las categorías analizadas, sugiriendo su relevancia dentro de la experiencia de compra.

-----

## 🔗 Links

- [Ver Dashboard en vivo](https://gomezcelena21.github.io/meli-analytics)
- [LinkedIn](https://www.linkedin.com/in/TU_USUARIO)

-----

## Sobre el proyecto

Este proyecto fue desarrollado con fines educativos y de portfolio para demostrar habilidades en:

- Análisis de datos
- Visualización de información
- Storytelling con datos
- Diseño de dashboards
- Desarrollo web aplicado a Analytics

-----

## Autora

**Celena Gómez**

Data Analytics Portfolio Project • 2026