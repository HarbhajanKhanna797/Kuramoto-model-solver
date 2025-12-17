import networkx as nx
import matplotlib.pyplot as plt
import matplotlib.patches as mpatches
import matplotlib.lines as mlines
import numpy as np

N = 6

GRAPH_TYPE = 'mobius_ladder'

N = 4
final_phases = [
     1.570418,
     1.574194,
     4.712011,
     4.715787
]

# N = 6
# final_phases = [
#     1.564753,
#     1.572488,
#     1.581713,
#     4.706346,
#     4.714081,
#     4.723306
# ]

# N = 8
# final_phases = [
#     1.563922,
#     1.569970,
#     1.574193,
#     1.581973,
#     4.705514,
#     4.711562,
#     4.715786,
#     4.723566
# ]

def generate_graph(N, graph_type):
    """
    Generates a networkx graph object based on N and graph_type.
    """
    print(f"Generating graph: N={N}, Type='{graph_type}'")
    
    if graph_type == 'mobius_ladder':
        if N == 4:
            print("Note: N=4 Mobius Ladder is the complete graph K4.")
            G = nx.complete_graph(N)
        elif N % 2 != 0:
            raise ValueError(f"Mobius Ladder graph must have an even number of nodes. Got N={N}")
        else:
            # --- Corrected Mobius Ladder construction ---
            print(f"Note: Building ML_{N} graph manually.")
            G = nx.Graph()
            G.add_nodes_from(range(N))
            
            edges = []
            half_n = N // 2
            
            for i in range(N):
                # Add cycle edges: (i, i+1)
                edges.append((i, (i + 1) % N))
                # Add "rung" edges: (i, i + N/2)
                edges.append((i, (i + half_n) % N))
            
            G.add_edges_from(edges)
            # --- End Correction ---
        
    elif graph_type == 'random_cubic':
        if N % 2 != 0:
            raise ValueError(f"Random Cubic graph must have an even number of nodes. Got N={N}")
        G = nx.random_regular_graph(3, N, seed=42)
        
    elif graph_type == 'erdos_renyi':
        G = nx.erdos_renyi_graph(N, 0.1, seed=42)
        
    else:
        raise ValueError(f"Unknown graph type: '{graph_type}'.")
        
    return G

def get_partitions(phases):
    """
    Assigns each node to a partition (A or B) based on its final phase.
    Rule:
    - Group A (Blue, ≈ 0 or 2π): phase < π/2 or phase > 3π/2
    - Group B (Yellow, ≈ π): π/2 <= phase <= 3π/2
    """
    partitions = {}
    half_pi = np.pi / 2
    three_half_pi = 3 * np.pi / 2
    
    for i, phase in enumerate(phases):
        if (phase < half_pi) or (phase > three_half_pi):
            partitions[i] = 'A'
        else:
            partitions[i] = 'B'
            
    print(f"Partitions found: {partitions}")
    return partitions

def visualize_solution(G, partitions):
    """
    Draws the graph with nodes colored by partition.
    All existing edges are drawn as solid black lines.
    """
    color_map = {'A': '#3b82f6', 'B': '#f59e0b'}
    node_colors = [color_map[partitions[node]] for node in G.nodes()]

    # We still need to calculate the cut count for the title
    cut_edges_count = 0
    for u, v in G.edges():
        if partitions[u] != partitions[v]:
            cut_edges_count += 1
            
    total_edges = G.number_of_edges()
    print(f"Analysis: {cut_edges_count} edges CUT out of {total_edges} total edges.")

    plt.figure(figsize=(12, 10))
    pos = nx.circular_layout(G)

    nx.draw_networkx_nodes(
        G, pos,
        node_color=node_colors,
        node_size=1200,
        edgecolors='#333' 
    )
    
    nx.draw_networkx_labels(
        G, pos,
        font_size=16,
        font_weight='bold',
        font_color='white'
    )

    # --- MODIFICATION ---
    # Draw ALL edges in solid black
    nx.draw_networkx_edges(
        G, pos,
        edgelist=G.edges(), # Draw all edges
        edge_color='#111827', # Black color
        style='solid',
        width=2.5
    )
    # --- END MODIFICATION ---

    blue_patch = mpatches.Patch(color='#3b82f6', label='Group A (Phase ≈ 0 or 2π)')
    yellow_patch = mpatches.Patch(color='#f59e0b', label='Group B (Phase ≈ π)')

    # --- MODIFICATION ---
    # Removed edge definitions from the legend
    plt.legend(
        handles=[blue_patch, yellow_patch],
        loc='upper right',
        fontsize=12,
        bbox_to_anchor=(1.1, 1.1)
    )
    # --- END MODIFICATION ---

    plt.title(
        f"MaxCut Solution for N={N} {GRAPH_TYPE.replace('_', ' ').title()}\n"
        f"Result: {cut_edges_count} / {total_edges} Edges Cut",
        fontsize=20,
        fontweight='bold'
    )
    plt.axis('off')
    plt.tight_layout()

    plt.savefig(f"maxcut_solution_N{N}.png", dpi=300, bbox_inches='tight')
    print(f"Saved graph visualization to maxcut_solution_N{N}.png")
    plt.show()

if __name__ == "__main__":
    if len(final_phases) != N:
        print(f"Error: N is set to {N} but {len(final_phases)} phase values were provided.")
    else:
        G = generate_graph(N, GRAPH_TYPE)
        partitions = get_partitions(final_phases)
        visualize_solution(G, partitions)