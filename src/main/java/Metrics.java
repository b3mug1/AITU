import java.util.List;

public class Metrics {
    public List<Edge> mstEdges;
    public int totalCost;
    public int operations;
    public double executionTime;

    public Metrics(List<Edge> mstEdges, int totalCost, int operations, double executionTime) {
        this.mstEdges = mstEdges;
        this.totalCost = totalCost;
        this.operations = operations;
        this.executionTime = executionTime;
    }
}
