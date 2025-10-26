import java.util.*;

public class PrimAlgorithm {
    public static Metrics run(List<Edge> edges, List<String> nodes) {
        long start = System.nanoTime();
        int operations = 0;

        Set<String> mstSet = new HashSet<>();
        List<Edge> mstEdges = new ArrayList<>();

        String startNode = nodes.get(0);
        mstSet.add(startNode);

        while (mstSet.size() < nodes.size()) {
            Edge minEdge = null;
            for (Edge e : edges) {
                operations++;
                if (mstSet.contains(e.from) ^ mstSet.contains(e.to)) {
                    if (minEdge == null || e.weight < minEdge.weight)
                        minEdge = e;
                }
            }
            if (minEdge == null) break;
            mstEdges.add(minEdge);
            mstSet.add(minEdge.from);
            mstSet.add(minEdge.to);
        }

        int totalCost = mstEdges.stream().mapToInt(e -> e.weight).sum();
        long end = System.nanoTime();

        return new Metrics(mstEdges, totalCost, operations, (end - start) / 1_000_000.0);
    }
}
