# Análisis de Grafos Sociales con Neo4j y Graph Data Science (GDS)

Proyecto práctico de análisis de redes sociales utilizando **Neo4j AuraDB Professional** y la librería **Graph Data Science (GDS)** para calcular métricas de centralidad, detectar comunidades y realizar predicción de enlaces.

## 🛠️ Tecnologías
* **Base de datos orientada a grafos:** Neo4j AuraDB (Cypher)
* **Análisis de grafos:** Aura Graph Analytics (GDS)

## 📊 Datos del grafo
Red social dirigida con **10 nodos (`Usuario`)** y **19 relaciones (`SIGUE`)**, modelada a partir de un conjunto inicial al que se añadió el nodo `Patricia López Sevilla` conectado con `Borja` y `Roberto`.

![Grafo social](captura-grafo.png)

## 🚀 Algoritmos aplicados
1. **Medidas de Centralidad**
   * *Degree Centrality* (`gds.degree.stream`) para obtener seguidores (grado de entrada).
   * *Betweenness Centrality* (`gds.betweenness.stream`) para medir la intermediación en la red.
2. **Detección de Comunidades**
   * Conversión de relaciones a no dirigidas (`SIGUE_UNDIRECTED`).
   * *Triangle Count* (`gds.triangleCount.stream`) para identificar agrupaciones.
   * *Strongly Connected Components* (`gds.scc.stream`) para separar las dos componentes fuertemente conexas.
3. **Predicción de Enlaces**
   * *Common Neighbors* (`gds.linkprediction.commonNeighbors`).
   * *Resource Allocation* (`gds.linkprediction.resourceAllocation`), comparando nodos cercanos (`Luis` y `Dolores`: `1.23`) frente a nodos desconectados (`Carmelo` y `Aitor`: `0.0`).