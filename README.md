# Modelo de nicho ecológico de *Oophaga histrionica* en Colombia

Este repositorio contiene los datos, los scripts y los resultados de un modelo de distribución potencial de *Oophaga histrionica* (Anura: Dendrobatidae) en Colombia. El modelo se ajustó con MaxEnt a partir de registros de presencia de GBIF y variables bioclimáticas de WorldClim. El mapa de idoneidad resultante se cruzó con las áreas protegidas del RUNAP para estimar qué proporción del hábitat de la especie en la región Pacífica cuenta con protección.

## Datos

Los registros de presencia provienen de GBIF. Tras la depuración quedaron 262 localidades en Colombia, disponibles en `Oophaga_histrionica.csv`. El archivo `Oophaga_histrionica_MaxEnt_points.csv` contiene los puntos separados por punto y coma.

Las variables ambientales corresponden a WorldClim 2.1, con una resolución de 30 segundos de arco (cerca de 1 km), recortadas al territorio colombiano. El modelo final emplea cinco:

| Variable | Descripción |
|---|---|
| BIO1 | Temperatura media anual |
| BIO4 | Estacionalidad de la temperatura |
| BIO7 | Rango anual de temperatura |
| BIO15 | Estacionalidad de la precipitación |
| BIO16 | Precipitación del trimestre más húmedo |

## Métodos

### Depuración de registros

El script `01_limpieza_GBIF_Oophaga.R` descarta los registros sin coordenadas y aplica las pruebas de `CoordinateCleaner` para capitales, centroides, coordenadas iguales, ceros y puntos en el mar. Después conserva los registros de Colombia y aplica con `spThin` una distancia mínima de 1 km entre localidades.

### Preparación de las variables

El script `02_bioclim_correlation.R` calcula la matriz de correlación entre variables sobre una muestra aleatoria de 10 000 celdas. El script `03_convertion.R` convierte las capas de GeoTIFF a ASCII, el formato de entrada de MaxEnt, y asigna el valor -9999 a las celdas sin datos.

### Modelado

El modelo se ajustó en MaxEnt 3.4.4 con validación cruzada de cinco particiones. MaxEnt omitió dos localidades sin información ambiental, por lo que cada réplica utilizó 208 registros de entrenamiento y 52 de prueba. La importancia de las variables se evaluó también mediante pruebas de jackknife.

### Análisis espacial

En ArcGIS Pro, el promedio de las cinco réplicas se reclasificó en cuatro categorías de idoneidad, que luego se cruzaron con las áreas protegidas de la región Pacífica.

| Categoría | Intervalo de idoneidad |
|---|---|
| Zonas no aptas | 0,0 a 0,2 |
| Idoneidad baja | 0,2 a 0,5 |
| Idoneidad alta | 0,5 a 0,8 |
| Hábitat óptimo | 0,8 a 1,0 |

## Resultados

El AUC de prueba promedio fue de 0,952, con una desviación estándar de 0,010 entre réplicas. El AUC de entrenamiento promedio fue de 0,956.

La estacionalidad de la temperatura (BIO4) fue la variable con mayor peso en el modelo. En el jackknife, también fue la que más ganancia aportó por sí sola y la que más la redujo al excluirse.

| Variable | Contribución (%) | Importancia por permutación (%) |
|---|---:|---:|
| BIO4 | 61,8 | 72,7 |
| BIO16 | 16,6 | 9,5 |
| BIO1 | 9,6 | 8,2 |
| BIO7 | 8,4 | 5,2 |
| BIO15 | 3,5 | 4,3 |

Las categorías de idoneidad alta y hábitat óptimo suman 41 944 km² en la región Pacífica. De esa superficie, 4 616 km² (11,0 %) se encuentran dentro de áreas protegidas.

| Categoría | Área total (km²) | Área protegida (km²) | Protegido (%) |
|---|---:|---:|---:|
| Zonas no aptas | 54 332 | 7 330 | 13,5 |
| Idoneidad baja | 35 005 | 3 398 | 9,7 |
| Idoneidad alta | 26 536 | 2 325 | 8,8 |
| Hábitat óptimo | 15 408 | 2 291 | 14,9 |

## Consideraciones para la interpretación

El modelo estima idoneidad climática y no demuestra la presencia de la especie en las zonas que clasifica como aptas. No incorpora cobertura vegetal, barreras geográficas ni interacciones biológicas. Los registros de GBIF pueden reflejar un esfuerzo de muestreo desigual, y el AUC depende de la extensión del área de estudio.

## Estructura del repositorio

| Ruta | Contenido |
|---|---|
| `01_limpieza_GBIF_Oophaga.R` | Depuración de los registros de presencia |
| `02_bioclim_correlation.R` | Correlación entre variables bioclimáticas |
| `03_convertion.R` | Conversión de capas a formato ASCII |
| `Bio_maxent/` | Seis variables candidatas en GeoTIFF |
| `Bio_maxent_final/` | Subconjunto de tres variables (BIO1, BIO7 y BIO16) |
| `Oophaga_Colombia/` | Salidas de MaxEnt: réplicas, métricas, curvas de respuesta e informes HTML |
| `Modelo_nicho_Oophaga_2026/Bio_co/` | Variables recortadas a Colombia; `Bio_co_tiff/` incluye las cinco del modelo final |
| `Modelo_nicho_Oophaga_2026/Oophaga_nich_model/` | Proyecto de ArcGIS Pro, geodatabase y ráster promedio y de desviación estándar |
| `Nicho_Oophaga_Colombia/` | Proyecto de RStudio |
| `porcentaje_protegido.xlsx` | Superficie protegida por categoría de idoneidad |
| `significado de las bios para anfibios.docx` | Notas sobre el significado ecológico de las variables |

El informe principal del modelo es `Oophaga_Colombia/Oophaga_histrionica.html`. Para consultarlo con sus figuras, es necesario clonar el repositorio y abrir el archivo en un navegador.

## Reproducción del análisis

Se requieren R, MaxEnt 3.4.4 y ArcGIS Pro. Los paquetes de R son `dplyr`, `readr`, `sf`, `rgbif`, `CoordinateCleaner`, `rnaturalearth`, `spThin`, `terra` y `corrplot`.

Los scripts contienen rutas absolutas del equipo en el que se desarrolló el análisis y deben modificarse antes de ejecutarlos. El archivo original de GBIF (`occurrence.txt`) no está incluido, de modo que el primer script requiere una descarga propia. El ajuste de MaxEnt puede repetirse con `Oophaga_histrionica.csv` y las capas de `Bio_co_tiff/`, una vez convertidas a ASCII.

## Referencias

Aiello-Lammens, M. E., Boria, R. A., Radosavljevic, A., Vilela, B. y Anderson, R. P. (2015). spThin: an R package for spatial thinning of species occurrence records for use in ecological niche models. *Ecography*, 38(5), 541-545.

Fick, S. E. y Hijmans, R. J. (2017). WorldClim 2: new 1-km spatial resolution climate surfaces for global land areas. *International Journal of Climatology*, 37(12), 4302-4315.

Phillips, S. J., Anderson, R. P. y Schapire, R. E. (2006). Maximum entropy modeling of species geographic distributions. *Ecological Modelling*, 190(3-4), 231-259.

Zizka, A., Silvestro, D., Andermann, T., Azevedo, J., Duarte Ritter, C., Edler, D., et al. (2019). CoordinateCleaner: standardized cleaning of occurrence records from biological collection databases. *Methods in Ecology and Evolution*, 10(5), 744-751.
