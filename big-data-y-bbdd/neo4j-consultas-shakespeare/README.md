# Consultas Avanzadas en Neo4j (Dataset Shakespeare)

Práctica de **Big Data Aplicado** centrada en el diseño y ejecución de consultas **Cypher** sobre una base de datos orientada a grafos que relaciona tres ámbitos en torno a William Shakespeare: literario, teatral y geoespacial.

## 🛠️ Tecnologías
* **Base de datos orientada a grafos:** Neo4j AuraDB
* **Lenguaje de consulta:** Cypher

## 📊 Estructura del grafo
17 nodos distribuidos en autores (`Author`), obras (`Play`), producciones (`Production`), representaciones (`Performance`), compañías (`Company`), recintos (`Venue`), usuarios (`User`), reseñas (`Review`) y entidades geográficas (`Street`, `City`, `County`, `Country`).

## 🚀 Consultas implementadas
1. **Patrones de múltiples saltos y agregación:** conteo de representaciones en *Newcastle* ordenadas por frecuencia (`count` + `ORDER BY`).
2. **Filtrado geográfico:** obtención de ciudades pertenecientes al condado de *Tyne and Wear* en *England*.
3. **Encadenamiento con `WITH`:** cálculo de fecha más reciente, más antigua y total de funciones en *Newcastle* (`max`, `min`, `count`).
4. **Agrupación en listas (`COLLECT`):** generación de un array de objetos con condado, obra y fecha de representación.
5. **Análisis de reseñas:** total de representaciones de obras comentadas por *Billy* (usando la relación real `:RATED`).