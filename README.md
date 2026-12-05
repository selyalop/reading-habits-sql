# ¿Cómo lee España en comparación con Europa?

Proyecto SQL del bootcamp de Data Analytics de Ironhack. Compara los hábitos de lectura de España con los del resto de la Unión Europea y analiza quién lee en España, cuánto y qué temas. Todos los datos son de 2022.

## Fuentes

- **Eurostat:** porcentaje de población según los libros leídos en el último año, por sexo, edad y nivel de estudios (33 países, 2022).
- **Ministerio de Cultura:** microdatos de la Encuesta de Hábitos y Prácticas Culturales 2021-2022 (14 524 personas).

Los microdatos son de acceso restringido y **no están en este repositorio**. Se pueden solicitar al Ministerio de Cultura.

## Estructura

| Carpeta | Contenido |
| --- | --- |
| `data/raw/` | Datos originales (solo Eurostat; los microdatos no se suben) |
| `data/clean/` | CSV limpios, uno por tabla |
| `docs/` | Diseño de registro y cuestionario de la encuesta |
| `notebooks/` | Limpieza en Python y generación de los `INSERT INTO` |
| `sql/` | Creación de la base de datos, consultas y vistas |
| `presentation/` | Presentación final |

## Cómo reproducirlo

1. Instala las dependencias: `pip install -r requirements.txt`
2. Ejecuta los notebooks en orden: `01_clean_eurostat`, `02_clean_survey` y `03_generate_inserts`.
3. En MySQL Workbench, ejecuta en orden: `01_create_tables.sql`, `02_insert_data.sql` (lo genera el notebook 03), `03_queries.sql` y `04_views.sql`.

## Principales conclusiones

- España lee algo más que la media de la UE (42,5 % de no lectores frente al 44,8 %) y es la excepción del sur de Europa.
- En España lee el 61,7 % de la población; la edad y los estudios marcan las mayores diferencias.
- La novela domina la lectura de ocio, con la novela histórica en cabeza.
- Mujeres y hombres leen casi lo mismo, salvo la novela sentimental.