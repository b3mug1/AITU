import com.google.gson.*;
import java.io.*;
import java.util.*;

public class Main {
    public static void main(String[] args) throws IOException {
        Gson gson = new GsonBuilder().setPrettyPrinting().create();
        JsonObject inputData = gson.fromJson(new FileReader("input.json"), JsonObject.class);
        JsonArray graphs = inputData.getAsJsonArray("graphs");

        JsonObject output = new JsonObject();
        JsonArray resultsArray = new JsonArray();

        for (JsonElement element : graphs) {
            JsonObject g = element.getAsJsonObject();

            int graphId = g.get("id").getAsInt();
            List<String> nodes = new ArrayList<>();
            g.getAsJsonArray("nodes").forEach(n -> nodes.add(n.getAsString()));

            List<Edge> edges = new ArrayList<>();
            g.getAsJsonArray("edges").forEach(e -> {
                JsonObject eo = e.getAsJsonObject();
                edges.add(new Edge(
                        eo.get("from").getAsString(),
                        eo.get("to").getAsString(),
                        eo.get("weight").getAsInt()
                ));
            });

            // --- запуск алгоритмов ---
            Metrics prim = PrimAlgorithm.run(edges, nodes);
            Metrics kruskal = KruskalAlgorithm.run(edges, nodes);

            // --- построение JSON результата ---
            JsonObject resultObj = new JsonObject();
            resultObj.addProperty("graph_id", graphId);

            // input stats
            JsonObject stats = new JsonObject();
            stats.addProperty("vertices", nodes.size());
            stats.addProperty("edges", edges.size());
            resultObj.add("input_stats", stats);

            // prim result
            JsonObject primObj = new JsonObject();
            JsonArray primEdges = new JsonArray();
            for (Edge e : prim.mstEdges) {
                JsonObject eo = new JsonObject();
                eo.addProperty("from", e.from);
                eo.addProperty("to", e.to);
                eo.addProperty("weight", e.weight);
                primEdges.add(eo);
            }
            primObj.add("mst_edges", primEdges);
            primObj.addProperty("total_cost", prim.totalCost);
            primObj.addProperty("operations_count", prim.operations);
            primObj.addProperty("execution_time_ms", prim.executionTime);
            resultObj.add("prim", primObj);

            // kruskal result
            JsonObject kruskalObj = new JsonObject();
            JsonArray kruskalEdges = new JsonArray();
            for (Edge e : kruskal.mstEdges) {
                JsonObject eo = new JsonObject();
                eo.addProperty("from", e.from);
                eo.addProperty("to", e.to);
                eo.addProperty("weight", e.weight);
                kruskalEdges.add(eo);
            }
            kruskalObj.add("mst_edges", kruskalEdges);
            kruskalObj.addProperty("total_cost", kruskal.totalCost);
            kruskalObj.addProperty("operations_count", kruskal.operations);
            kruskalObj.addProperty("execution_time_ms", kruskal.executionTime);
            resultObj.add("kruskal", kruskalObj);

            // добавляем в общий список
            resultsArray.add(resultObj);

            // вывод в консоль
            System.out.println("\nGraph ID: " + graphId);
            System.out.println("Prim  → Cost: " + prim.totalCost + ", Ops: " + prim.operations + ", Time: " + prim.executionTime + " ms");
            System.out.println("Kruskal → Cost: " + kruskal.totalCost + ", Ops: " + kruskal.operations + ", Time: " + kruskal.executionTime + " ms");
        }

        output.add("results", resultsArray);

        // --- запись в файл ---
        try (FileWriter fw = new FileWriter("output.json")) {
            gson.toJson(output, fw);
            System.out.println("\n✅ Results saved to output.json (formatted as required)");
        }
    }
}
