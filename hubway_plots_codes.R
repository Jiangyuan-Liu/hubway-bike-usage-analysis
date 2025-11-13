# Final Draft

setwd("/Users/jiangyuanliu/Documents/Semester 4/PPUA5302/Project2/hubway_2011_07_through_2013_11/")
edges <- read.csv("hubway_trips.csv",stringsAsFactors = F)
nodes <- read.csv("hubway_stations.csv",stringsAsFactors = F)

# filter out removed stations
removed_nodes <- nodes$id[nodes$status == "Removed"]
nodes <- nodes[!nodes$status == "Removed",]
edges <- edges[!(edges$strt_statn %in% removed_nodes | edges$end_statn %in% removed_nodes),]
# convert to date type (24 hours)
library(lubridate)
edges$start_date <- mdy_hms(edges$start_date)
edges$end_date <- mdy_hms(edges$end_date)

# filtered nodes
unique(sort(edges$strt_statn)) - unique(sort(edges$end_statn))
nodes <- nodes[nodes$id %in% sort(edges$strt_statn),]
# regular expression (modify the station names)
nodes$station <- sub("\\. .*", "\\.",nodes$station)
nodes$station[c(8,93)] <- c("B.U. Central","E. Cottage St at Columbia Rd")
nodes$station <- sub(" [/-] .*", "",nodes$station)
nodes$station <- sub(" at .*", "",nodes$station)

# google map (point size according to the number of bike trips started from that station)
library(dplyr)
edges %>% group_by(strt_statn) %>% summarise(start_weight=n()) -> start_sta_df
start_sta_df <- start_sta_df[complete.cases(start_sta_df), ] # remove NA

edges %>% group_by(end_statn) %>% summarise(end_weight=n()) -> end_sta_df
end_sta_df <- end_sta_df[complete.cases(end_sta_df), ] # remove NA

all.equal(start_sta_df$strt_statn, end_sta_df$end_statn) # same order
total_traffic <- data.frame(statn = start_sta_df$strt_statn, total_weight = start_sta_df$start_weight + end_sta_df$end_weight)

all.equal(nodes$id, total_traffic$statn) # same order
total_traffic <- cbind(total_traffic, start_sta_df$start_weight, end_sta_df$end_weight, nodes$lat, nodes$lng)
names(total_traffic) <- c("statn", "total_weight", "start_weight", "end_weight", "lat", "lng")

lat_range <- range(total_traffic$lat)
lng_range <- range(total_traffic$lng)
# add/minus 0.004 to give little space
library(ggmap)
pdf("plots/bostonmap_plot.pdf")
get_map(location = "boston", zoom = 12, maptype = "roadmap") %>% ggmap() + geom_point(data = total_traffic, aes(x = lng, y = lat, size = start_weight, color = start_weight), alpha=0.7) +scale_color_gradient(low="blue", high="red")+ xlim(lng_range[1]-0.004, lng_range[2]+0.004) + ylim(lat_range[1]-0.004, lat_range[2]+0.004)  + theme(axis.line=element_blank(),axis.text.x=element_blank(),
                                                                                       axis.text.y=element_blank(),axis.ticks=element_blank(),
                                                                                       axis.title.x=element_blank(),
                                                                                       axis.title.y=element_blank()
                                                                                      )
dev.off()





# heatmap_bike_out_average_per_day
edges <- mutate(edges, hour = hour(start_date))

edges %>% group_by(hour, strt_statn) %>% summarise(weight_hour_statn = n()) -> weight_hour_statn_df
days <- as.numeric(sort(edges$start_date)[length(edges$start_date)] - sort(edges$start_date)[1])
weight_hour_statn_df$weight_hour_statn <- weight_hour_statn_df$weight_hour_statn/days
weight_hour_statn_df$hour <- weight_hour_statn_df$hour + 1

heatmap_matrix <- matrix(rep(0, 24*max(nodes$id)), ncol = 24)
for (i in 1:nrow(weight_hour_statn_df)) {
  heatmap_matrix[weight_hour_statn_df$strt_statn[i],weight_hour_statn_df$hour[i]] <- weight_hour_statn_df$weight_hour_statn[i]
}

heatmap_matrix <- heatmap_matrix[nodes$id,]
dimnames(heatmap_matrix) <- list(nodes$station, 0:23)
# normalization on each column (time)
normalized_matrix <- apply(heatmap_matrix,2,function(x) (x-min(x))/max(x-min(x)))
library(pheatmap)
library(RColorBrewer)
pdf("plots/heatmap_bike_out_average_per_day.pdf", height = 15)
pheatmap(normalized_matrix,cluster_cols = F,color = colorRampPalette(rev(brewer.pal(n = 7, name = "RdYlBu")))(100), fontsize_row = 7)
dev.off()


# heatmap_bike_in_average_per_day
edges <- mutate(edges, end_hour = hour(end_date))

edges %>% group_by(end_hour, end_statn) %>% summarise(weight_end_hour_statn = n()) -> weight_end_hour_statn_df
days <- as.numeric(sort(edges$end_date)[length(edges$end_date)] - sort(edges$end_date)[1])
weight_end_hour_statn_df$weight_end_hour_statn <- weight_end_hour_statn_df$weight_end_hour_statn/days
weight_end_hour_statn_df$end_hour <- weight_end_hour_statn_df$end_hour + 1

heatmap_bike_in_matrix <- matrix(rep(0, 24*max(nodes$id)), ncol = 24)
for (i in 1:nrow(weight_end_hour_statn_df)) {
  heatmap_bike_in_matrix[weight_end_hour_statn_df$end_statn[i],weight_end_hour_statn_df$end_hour[i]] <- weight_end_hour_statn_df$weight_end_hour_statn[i]
}

heatmap_bike_in_matrix <- heatmap_bike_in_matrix[nodes$id,]
dimnames(heatmap_bike_in_matrix) <- list(nodes$station, 0:23)
# normalization on each column (time)
normalized_matrix <- apply(heatmap_bike_in_matrix,2,function(x) (x-min(x))/max(x-min(x)))
library(pheatmap)
library(RColorBrewer)
pdf("plots/heatmap_bike_in_average_per_day.pdf", height = 15)
pheatmap(normalized_matrix,cluster_cols = F,color = colorRampPalette(rev(brewer.pal(n = 7, name = "RdYlBu")))(100))
dev.off()


# net accumulation average per day
dim(heatmap_matrix)
dim(heatmap_bike_in_matrix)

net_bike_heatmap_matrix <- heatmap_bike_in_matrix - heatmap_matrix
# normalized_matrix <- apply(net_bike_heatmap_matrix,2,function(x) (x-min(x))/max(x-min(x)))
pdf("plots/heatmap_net_average_per_day_without_normalization_version2_with_different_colorScale2.pdf", height = 15)
pheatmap(net_bike_heatmap_matrix,cluster_cols = F,color = colorRampPalette(rev(brewer.pal(n = 7, name = "RdBu")))(100),fontsize_row = 7,treeheight_row = 0,border_color = "white")
dev.off()




# network
library(igraph)
library(dplyr)
net.df <- edges[c(6,8)]
net.df_removedNA <- net.df[complete.cases(net.df), ]
net.df_removedNA <- net.df
net.df_removedNA %>% group_by(strt_statn,end_statn) %>% summarise(Weight=n()) -> net_df_final
mis <- graph.data.frame(net_df_final[net_df_final$Weight > 1000,]) # filter out weight less than 1000
# need to normalize the weight (in order to distinguish the width of arrow)
normalized_weight <- (E(mis)$Weight - min(E(mis)$Weight))/max((E(mis)$Weight - min(E(mis)$Weight))) # normalized weight from 0 to 1
E(mis)$width <- normalized_weight*10
# E(mis)$width <- E(mis)$Weight/900
V(mis)$degree       <-  igraph::degree(mis, normalized = TRUE)
V(mis)$betweenness  <-  igraph::betweenness(mis, normalized = TRUE)
V(mis)$closeness    <-  igraph::closeness(mis, normalized = TRUE)

V(mis)$size  <- V(mis)$degree*50

# V(mis)[order(V(mis)$degree, decreasing = T)[1:5]] # 5 greatest degrees

# pdf("network_weightGreaterthan1000.pdf")
pdf("plots/network_weightGreaterthan1000_normalized_weight.pdf")
set.seed(111)
plot(mis,  vertex.color = "lightblue", edge.arrow.size=.05, edge.curved=.1, vertex.label.cex = 0.5)
dev.off()

# different package
library(igraph)
library(ggraph)
library(tidygraph)
library(dplyr)
net.df <- edges[c(6,8)]
net.df_removedNA <- net.df[complete.cases(net.df), ]
net.df_removedNA <- net.df
net.df_removedNA %>% group_by(strt_statn,end_statn) %>% summarise(Weight=n()) -> net_df_final
net_df_final <- net_df_final[net_df_final$Weight > 1000,]
nodes_df <- nodes[nodes$id %in% sort(unique(c(net_df_final$strt_statn, net_df_final$end_statn))), c(1,3)]

mis <- graph_from_data_frame(d=net_df_final, vertices=nodes_df, directed=T)
V(mis)$degree       <-  igraph::degree(mis, normalized = TRUE)

g <- ggraph(mis) + theme_graph()
pdf("plots/network_weightGreaterthan1000_normalized_weight.pdf", height = 10, width = 10)
set.seed(1111)
g + geom_edge_fan(
  aes(width = Weight),
  arrow = arrow(length = unit(1, 'mm')),
  end_cap = circle(3, 'mm'),
  alpha = 0.7,
  edge_colour = "#66CD00"
) + geom_node_point(aes(size = degree), color = "#A9A9A9") + geom_edge_loop(
  aes(width = Weight),
  arrow = arrow(length = unit(2, 'mm')),
  end_cap = circle(1, 'mm'),
  alpha = 0.7,
  edge_colour = "#66CD00"
) + scale_edge_width(range = c(0.2, 2)) +  geom_node_text(aes(label = station), size = 3,colour = "black")
dev.off()



# Pie chart (the total trips (casual, registered male, registered female))
pie_df <- select(edges, c(gender, subsc_type))
x <- c(sum(pie_df$gender == "Male"), sum(pie_df$gender == "Female"), sum(pie_df$subsc_type == "Casual"))

lbls <- c("Registered Males", "Registered Females", "Casual")
pct <- round(x/sum(x)*100)
lbls <- paste0(lbls, ": trips: ", x, " (%", pct, ")") # add percents to labels
# get ggplot2 default colors
gg_color_hue <- function(n) {
  hues = seq(15, 375, length = n + 1)
  hcl(h = hues, l = 65, c = 100)[1:n]
}
pdf("plots/TotalAmountPie.pdf",width = 10, height = 7)
pie(x, labels = lbls, cex = 0.7, col = gg_color_hue(6), main="The proportions of the number of trips")
dev.off()



# duration frequency (continuing)
new_df <- edges
new_df$gender[new_df$gender == ""] <- "Casual"
new_df$duration <- abs(new_df$duration/3600) # convert second to hour

df1 <- data.frame(subsc_type = c(rep("Registered", 11), rep("Casual", 11)), duraion_interval= factor(rep(c("<0:30", "0:30-1:00","1:00-1:30", "1:30-2:00","2:00-2:30","2:30-3:00", "3:00-3:30", "3:30-4:00", "4:00-4:30", "4:30-5:00",">5:00"),2), levels = c("<0:30", "0:30-1:00","1:00-1:30", "1:30-2:00","2:00-2:30","2:30-3:00", "3:00-3:30", "3:30-4:00", "4:00-4:30", "4:30-5:00",">5:00")),duration = c(sum(new_df$duration < 0.5 & new_df$subsc_type == "Registered"),
sum(0.5<new_df$duration & new_df$duration <1 & new_df$subsc_type == "Registered"),
sum(1<new_df$duration & new_df$duration <1.5 & new_df$subsc_type == "Registered"),
sum(1.5<new_df$duration & new_df$duration <2 & new_df$subsc_type == "Registered"),
sum(2<new_df$duration & new_df$duration <2.5 & new_df$subsc_type == "Registered"),
sum(2.5<new_df$duration & new_df$duration <3 & new_df$subsc_type == "Registered"),
sum(3<new_df$duration & new_df$duration <3.5 & new_df$subsc_type == "Registered"),
sum(3.5<new_df$duration & new_df$duration <4 & new_df$subsc_type == "Registered"),
sum(4<new_df$duration & new_df$duration <4.5 & new_df$subsc_type == "Registered"),
sum(4.5<new_df$duration & new_df$duration <5 & new_df$subsc_type == "Registered"),
sum(5<new_df$duration & new_df$subsc_type == "Registered"),
sum(new_df$duration < 0.5 & new_df$subsc_type == "Casual"),
sum(0.5<new_df$duration & new_df$duration <1 & new_df$subsc_type == "Casual"),
sum(1<new_df$duration & new_df$duration <1.5 & new_df$subsc_type == "Casual"),
sum(1.5<new_df$duration & new_df$duration <2 & new_df$subsc_type == "Casual"),
sum(2<new_df$duration & new_df$duration <2.5 & new_df$subsc_type == "Casual"),
sum(2.5<new_df$duration & new_df$duration <3 & new_df$subsc_type == "Casual"),
sum(3<new_df$duration & new_df$duration <3.5 & new_df$subsc_type == "Casual"),
sum(3.5<new_df$duration & new_df$duration <4 & new_df$subsc_type == "Casual"),
sum(4<new_df$duration & new_df$duration <4.5 & new_df$subsc_type == "Casual"),
sum(4.5<new_df$duration & new_df$duration <5 & new_df$subsc_type == "Casual"),
sum(5<new_df$duration & new_df$subsc_type == "Casual")))

pdf("plots/duration_freq_barchart.pdf", width = 10)
ggplot(data=df1, aes(x=duraion_interval, y=duration/1000, fill=subsc_type)) +
  geom_bar(stat="identity")+ scale_y_continuous(breaks=seq(0,2000,100))+ scale_fill_manual(values=c('lightgray','lightblue'))+ coord_flip() + ylab("Frequency (thousand trips)")
dev.off()










# zipcode_stations_map ( use previous total_traffic)
library(dplyr)
zipcode <- edges[c("zip_code","subsc_type")]
zipcode <- zipcode[zipcode$subsc_type == "Registered",]
zipcode %>% group_by(zip_code) %>% summarise(count = n()) -> zip_df
zip_df <- as.data.frame(zip_df)
zip_df <- zip_df[-1,]
zip_df$zip_code <- sub("'", "", zip_df$zip_code)
zip_df %>% group_by(zip_code) %>% summarise(total = sum(count)) -> zip_df
zip_df <- as.data.frame(zip_df)
library(zipcode)
data("zipcode")
zip_coord <- zipcode[zipcode$zip %in% zip_df$zip_code,]
names(zip_df)[1] <- "zip"

zip_coord_final <- merge(zip_df, zip_coord, by = "zip")

zip_coord_final$city[order(zip_coord_final$total,decreasing = T)][1:5] # top five zipcodes

library(dplyr)

library(RColorBrewer)

lat_range <- range(zip_coord_final$latitude)
lng_range <- range(zip_coord_final$longitude)

library(ggmap)
# zip_coord_final_filtered <- zip_coord_final[ 42.29< zip_coord_final$latitude & zip_coord_final$latitude < 42.44,]
# zip_coord_final_filtered <- zip_coord_final_filtered[-71.15<zip_coord_final_filtered$longitude & zip_coord_final_filtered$longitude < -71]
# total_traffic_filtered <- total_traffic[42.29 < total_traffic$lat & total_traffic$lat < 42.44,]
# total_traffic_filtered <- total_traffic_filtered[-71.15<total_traffic_filtered$lng & total_traffic_filtered$lng < -71,]
pdf("plots/zipcode_stations_map_with_differet_map2.pdf", width = 10)
get_map(location = "boston",
        zoom = 12,
        maptype = "toner-lite") %>% ggmap() + geom_point(
          data = zip_coord_final,
          aes(x = longitude, y = latitude, fill = total,size = total),
          shape = 22,
          alpha = 0.8
        ) + scale_fill_gradientn(colors = colorRampPalette(rev(brewer.pal(
          n = 11,
          name = "RdYlBu"
        )))(10)) + geom_point(
          data = total_traffic,
          aes(x = lng, y = lat, color = start_weight, size = start_weight),
          shape = 16,
          alpha = 0.7
        ) + scale_color_gradient(low = "blue", high = "red") + theme(
          axis.line = element_blank(),
          axis.text.x = element_blank(),
          axis.text.y =
            element_blank(),
          axis.ticks = element_blank(),
          axis.title.x =
            element_blank(),
          axis.title.y =
            element_blank()
        ) + scale_size(range = c(1, 8))
  
dev.off()






# line chart (weekdays and weekend)
library(dplyr)
edges <- mutate(edges, hour_start = hour(start_date))
edges <- mutate(edges, wday_start = wday(edges$start_date))


edges %>% group_by(subsc_type,wday_start, hour_start) %>% summarise(count_wday_hour = n()) -> df_wday

df_wday <- as.data.frame(df_wday)
df_wday$subsc_type <- as.factor(df_wday$subsc_type)

df_wday$hour_start[df_wday$wday_start == 3] <- df_wday$hour_start[df_wday$wday_start == 3] + 24   # Tue
df_wday$hour_start[df_wday$wday_start == 4] <- df_wday$hour_start[df_wday$wday_start == 4] + 24*2 # Wed
df_wday$hour_start[df_wday$wday_start == 5] <- df_wday$hour_start[df_wday$wday_start == 5] + 24*3
df_wday$hour_start[df_wday$wday_start == 6] <- df_wday$hour_start[df_wday$wday_start == 6] + 24*4
df_wday$hour_start[df_wday$wday_start == 7] <- df_wday$hour_start[df_wday$wday_start == 7] + 24*5
df_wday$hour_start[df_wday$wday_start == 1] <- df_wday$hour_start[df_wday$wday_start == 1] + 24*6

library(ggplot2)
pdf("plots/line_chart_wdays.pdf", width = 15)
ggplot(data = df_wday, aes(x=hour_start, y = count_wday_hour, color = subsc_type)) + geom_point(size = 1) + geom_line() + scale_x_continuous(breaks = c(8,8+24*(1:6),16,16+24*(1:6))) + scale_colour_manual(values=c("lightgray", "lightblue")) 
dev.off()




# bar chart (registered male, female): Age and the number of trips
age_df <- edges[c(12,13)]
  
age_df <- age_df[age_df$gender %in% c("Male", "Female"),]

library(dplyr)
age_df <- mutate(age_df, age = 2018 - birth_date)
age_df <- mutate(age_df, age_range = character(nrow(age_df)))

age_df <- age_df[complete.cases(age_df), ] # remove NA

age_df$age_range[age_df$age < 30] <- "<30"
age_df$age_range[age_df$age < 40 & 30<=age_df$age] <- "30s"
age_df$age_range[age_df$age < 50 & 40<=age_df$age] <- "40s"
age_df$age_range[age_df$age < 60 & 50<=age_df$age] <- "50s"
age_df$age_range[60<=age_df$age] <- "60+"

age_df$gender <- as.factor(age_df$gender)

age_df %>% group_by(gender,age_range) %>% summarise(count = n()) -> age_df1

age_df1 <- as.data.frame(age_df1)

age_df1$age_range <- factor(age_df1$age_range, levels = c("<30", "30s", "40s", "50s","60+"))

pdf("plots/bar_chart_age.pdf")
ggplot(data = age_df1, aes(x = age_range, y = count, fill=gender))+geom_bar(stat='identity', position='dodge')
dev.off()

age_df %>% group_by(gender) %>% summarise(mean(age))








# shiny version of heatmap
data <- list()
net_bike_heatmap_matrix_filtered_station <- net_bike_heatmap_matrix[-which(duplicated(rownames(net_bike_heatmap_matrix)) == TRUE),]



# rownames(net_bike_heatmap_matrix_filtered_station) <- str_pad(rownames(net_bike_heatmap_matrix_filtered_station),max(nchar(rownames(net_bike_heatmap_matrix_filtered_station))), "right")
for (i in 1:24) {
  df <- data.frame(station = rownames(net_bike_heatmap_matrix_filtered_station), value = net_bike_heatmap_matrix_filtered_station[,i], stringsAsFactors = FALSE)
  df$colour <- ifelse(df$value <= 0, "steelblue",
                       "firebrick1")
  df$station[df$value > 0] <- str_pad(df$station[df$value > 0], max(nchar(df$station[df$value > 0])),"right")
  df$station[df$value <= 0] <- str_pad(df$station[df$value <= 0], max(nchar(df$station[df$value <= 0])),"left")
  df$hjust <- ifelse(df$value > 0,1, -0.02)
  data[[i]] <- df
}


ggplot(df, aes(
  reorder(station,-value),
  value,
  label = station,
  hjust = hjust
)) + geom_text(aes(y = 0,
                   colour = colour), size = 2) + geom_bar(stat = "identity",
                                                aes(fill = colour)) + coord_flip() + labs(y = "Net accumulation of bikes", x = "") +
  scale_x_discrete(breaks = NULL) + theme_bw() + theme(legend.position =
                                                         "none")

saveRDS(data,file = "data.rds")




library(stringr)







