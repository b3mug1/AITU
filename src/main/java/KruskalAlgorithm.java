import java.util.*;

public class KruskalAlgorithm {
    public static Metrics run(List<Edge> edges, List<String> nodes) {
        long start = System.nanoTime();
        int operations = 0;

        Collections.sort(edges);
        DSU dsu = new DSU();
        dsu.makeSet(nodes);

        List<Edge> mstEdges = new ArrayList<>();

        for (Edge e : edges) {
            operations++;
            if (!dsu.find(e.from).equals(dsu.find(e.to))) {
                dsu.union(e.from, e.to);
                mstEdges.add(e);
            }
        }

        int totalCost = mstEdges.stream().mapToInt(e -> e.weight).sum();
        long end = System.nanoTime();

        return new Metrics(mstEdges, totalCost, operations, (end - start) / 1_000_000.0);
    }
}


