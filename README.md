# *My City in Time and Space: A Study of Hubway Bike Usage in Metro-Boston*

**Author:** *Jiangyuan Liu*  
**Dataset:** Hubway/Bluebikes Trip & Station Data (2011–2013)  
**Poster:** Included below  

---

## Final Poster

![](hubway_2011_07_through_2013_11hubway_2011_07_through_2013_11/Final_poster/project2_poster_Jiangyuan_Liu-1.png)

---

# Project Overview

This project analyzes **1.4 million Hubway bike-share trips** recorded across Boston from **July 2011 to November 2013**, examining how space, time, and demographics influence urban mobility.

Hubway (now Bluebikes) provides open historical trip data for research. All data used in this project were downloaded from the official Bluebikes System Data Portal.

---

# Data Source

This project uses publicly available **Hubway/Bluebikes system data**, including:

- Trip-level data (start/end station, duration, timestamps)  
- Station metadata (lat/long, station names)  
- Demographic fields present in early Hubway releases  

Data source:  
🔗 **https://bluebikes.com/system-data**

Hubway was rebranded as **Bluebikes** in 2018, but historical datasets (2011–2013) remain available for academic use.

---

# Key Questions

### 1. How does geography shape bike usage?
### 2. What are the most popular routes?
### 3. How does usage vary by hour and day?
### 4. What demographic patterns appear in the data?
### 5. How long do trips typically last?

---

# Methods & Workflow

### **Data Preparation**
- Removed defunct/closed stations  
- Parsed timestamps with `lubridate`  
- Cleaned station names using regex  
- Merged trip + station + ZIP metadata  
- Derived hour, weekday, duration variables  

### **Spatial & Temporal Analysis**
- Google Maps overlays using `ggmap`  
- Hourly inflow/outflow heatmaps  
- Net accumulation analysis  
- ZIP-code mapping for registered riders  

### **Network Analysis**
- Weighted directed networks using `igraph` + `ggraph`  
- Edge filtering (≥ 1,000 trips)  
- Degree, betweenness, and closeness centrality  

---

# Key Results

## **Station Activity**
- Kendall/MIT, Back Bay, and Central Square were the busiest clusters.
- ZIP codes **02139**, **02138**, and **02115** contributed the most registered riders.

## **Mobility Network (Major Corridors)**
Analysis of routes with **1,000+ trips** reveals several dominant corridors and key hubs:

### **Major Hubs**
- **MIT**
- **Boston Public Library**
- **South Station**

These stations show the highest connectivity and serve as anchors for mobility across the network.

### **High-Volume Corridors**

1. **Central Sq Post Office → Harvard Square**  
   Strong north–south student and commuter traffic through Cambridge.

2. **MIT → Lafayette Square**  
   A pronounced directional gradient, with far more trips traveling **from MIT to Lafayette Square**, reflecting typical morning/evening commute asymmetry.

3. **South Station → Boylston St**  
   A central Boston linkage connecting major commercial, employment, and transit zones.

### **Recreational Loop Trips**
Some stations exhibit many trips starting and ending at the same location—for example:  
- **The Esplanade**, reflecting recreational cycling along the Charles River.

Overall, the mobility network reveals a structure dominated by commuting flows through Cambridge and downtown Boston, complemented by recreational activity along waterfront and park areas.

## **Temporal Patterns**
- Registered users peak at **8 AM** and **5 PM** (work commute).
- Casual users peak on **weekends** and mid-day hours.

## **Demographic Patterns**
- Registered rider average age ≈ **40**  
- Casual rider average age ≈ **31**  
- ~70% of registered riders are male  

## **Trip Duration**
- **92%** of trips last **under 30 minutes**
- Large spike in returns at **0:29**, avoiding the 30-minute overage fee  

---

# Skills Demonstrated

### **Data Science**
- Time-series analysis  
- Spatial analytics  
- Network modeling  
- Exploratory data analysis (EDA)  
- Feature engineering  

### **R Programming**
- `dplyr`, `tidyr`, `lubridate`  
- `ggplot2`, `ggmap`, `pheatmap`  
- `igraph`, `ggraph`, `tidygraph`  
- `zipcode`  

### **Visualization**
- Heatmaps  
- Directed graphs  
- Spatial overlays  
- Multi-panel poster design  
