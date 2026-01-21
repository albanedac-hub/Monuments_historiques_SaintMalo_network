#install.packages("network")
#install.packages("tidyverse")
#install.packages("igraph")
#install.packages("visNetwork")
#install.packages("networkD3")

library(networkD3)
library(htmlwidgets)
library(dplyr)

# Lire les fichiers
nodes <- read.csv("data/nodes_MHclasses.csv")
edges <- read.csv("data/edges_MHclasses.csv")


# Ajustez les identifiants de bord pour qu'ils correspondent aux identifiants de nœud en commençant à 0
nodes_d3 <- mutate(nodes,
                   id = id - 1)

edges_d3 <- mutate(edges,
                   from = from - 1, 
                   to = to - 1)


# Définir les groupes et couleurs
group_names  <- c("Etat", "Commune de Saint-Malo", "Personne privée")
group_levels <- c("Etat", "Commune de Saint-Malo", "Personne privée")
group_colors <- c("#E41A1C", "#377EB8", "#4DAF4A")


# Créer le réseau
p <- forceNetwork(
  Links = edges_d3,
  Nodes = nodes_d3,
  Source = "from",
  Target = "to",
  NodeID = "label",
  Group = "group",
  colourScale = JS(sprintf(
    "d3.scaleOrdinal().domain(%s).range(%s)",
    jsonlite::toJSON(group_levels),
    jsonlite::toJSON(group_colors)
  )),
  opacity = 1,
  fontSize = 16,
  zoom = TRUE
)


# Mettre la légende
p <- onRender(p, '
function(el, x) {

  var svg = d3.select(el).select("svg");

  var legendData = [
    {label: "Etat", color: "#E41A1C"},
    {label: "Commune de Saint-Malo", color: "#377EB8"},
    {label: "Personne privée", color: "#4DAF4A"}
  ];

  var legend = svg.append("g")
    .attr("class", "legend")
    .attr("transform", "translate(20,20)");

  legend.selectAll("circle")
    .data(legendData)
    .enter()
    .append("circle")
    .attr("cx", 0)
    .attr("cy", function(d,i){ return i * 20; })
    .attr("r", 6)
    .style("fill", function(d){ return d.color; });

  legend.selectAll("text")
    .data(legendData)
    .enter()
    .append("text")
    .attr("x", 12)
    .attr("y", function(d,i){ return i * 20 + 4; })
    .text(function(d){ return d.label; })
    .style("font-size", "12px");
}
')

p

#je n'ai pas réussi à mettre un titre et donner mes sources (data.culture.gouv)

