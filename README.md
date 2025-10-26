# Optimization of a City Transportation Network
(Prim’s and Kruskal’s Algorithms for Minimum Spanning Tree)

📘 Objective
The goal of this project is to optimize a city’s transportation network by determining the minimum set of roads connecting all districts with the lowest possible total construction cost. This is achieved by applying Prim’s and Kruskal’s algorithms to find the Minimum Spanning Tree (MST) of a weighted undirected graph.

🧩 Problem Description
- Each district is represented as a vertex in the graph.
- Each potential road is an edge between two districts.
- The weight of an edge is the cost of constructing that road.

The resulting MST ensures:
- All districts are connected.
- The total cost of construction is minimized.

⚙️ Implementation Overview

Algorithms Implemented
- Prim’s Algorithm  
  Grows the MST from a starting vertex by repeatedly selecting the minimum weight edge connecting the tree to a new vertex.
- Kruskal’s Algorithm  
  Sorts all edges by weight and repeatedly adds the smallest edge that does not form a cycle (using a Disjoint Set Union — DSU structure).

Programming Language
- Java (OpenJDK 25)

Dependencies
- Gson 2.10.1 — for reading/writing JSON files.

📊 #Results_Summary
# Results Summary

| Graph ID | Vertices | Edges | MST Cost | Prim Ops | Kruskal Ops | Prim Time (ms) | Kruskal Time (ms) |
|---------:|---------:|------:|---------:|--------:|------------:|---------------:|------------------:|
| 1        | 5        | 7     | 16       | 28      | 7           | 2.8108         | 13.0498           |
| 2        | 4        | 5     | 6        | 15      | 5           | 0.061          | 0.027             |
| 3        | 6        | 9     | 14       | 45      | 9           | 0.027          | 0.0254            |

📊 Analysis and Comparison

⚡️ Algorithm Efficiency
- Kruskal’s algorithm is generally faster for sparse graphs, because it sorts fewer edges and uses efficient DSU operations (O(E log E) or O(E log V)).
- Prim’s algorithm performs better for dense graphs, especially when implemented with a priority queue (O(E log V) vs. O(V²) for a simple array-based implementation).

🧠 Observations from Results
- Both algorithms produced identical MST costs, confirming correctness.
- Kruskal used fewer operations and ran faster for the provided test cases, consistent with theoretical expectations for small and sparse graphs.
- Prim performed more comparisons due to its vertex-centric nature.

💬 Conclusions
- Correctness: Both Prim’s and Kruskal’s algorithms correctly generated the same MST cost for all datasets.
- Performance: Kruskal’s algorithm was more efficient in terms of operations and time for the given inputs.

Recommendation:
- Use Kruskal for sparse networks (few roads per district).
- Use Prim for dense networks or when an adjacency matrix representation is already available.

Scalability: With proper optimization (priority queues, adjacency lists), both algorithms scale well to large real-world city networks.

# Compile and run using Maven
```
mvn compile
mvn exec:java -Dexec.mainClass="java.Main"
```
or build a jar and run:
```bash
mvn clean package
java -jar target/city-mst-optimizer-1.0.0-jar-with-dependencies.jar "input.json" "output.json"
```

Ensure input.json is in the project root directory or provide exact path when running the program.

🧱 Code Readability & Repository Practices
- Classes are modular: each algorithm and data structure in a separate file.
- Variables and methods use meaningful names.
- Inline comments explain algorithmic logic.
- Project is version-controlled via Git and hosted on GitHub.
- JSON I/O ensures reproducible testing and easy comparison.
