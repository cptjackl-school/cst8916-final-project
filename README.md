
# Rideau Canal Monitoring System
The Rideau Canal Monitoring System is designed to track and analyze environmental conditions along the Rideau Canal using IoT sensors, Azure cloud services, and a web dashboard for real-time monitoring and data visualization.

## Student Information

- **Name:** Jack Loder
- **Student ID:** 040829366
- **Course:** CST8916 - Fall 2026
- **Repositories:**
  - [Main Documentation Repository](https://github.com/cptjackl/rideau-canal-monitoring)
  - [Sensor Simulation Repository](https://github.com/cptjackl/rideau-canal-sensor-simulation)
  - [Web Dashboard Repository](https://github.com/cptjackl/rideau-canal-dashboard)

## Scenario Overview

The Redeau Canal is a major tourist attration and an important historiacl site for the the culture of ottawa. Every year peple look forward to spending time on the ice skating, getting beaver tails, and seeing the sights. Maintaining the safety of the canal is crucial for making sure taht visitors are saf and free to enjoy the canal, and the first step in ensuring safety is monitoring the conditions of the canal.

The System is designed to provide continuous real time monitoring of the ice and enviromental condtions of the canal, and provide administrators and vistors a way to see the current status and data related to the canal.

## System Architecture
![System Architecture](architecture/CST8916-Final-Architecture.png)

### Data Flow
1. Iot Sensors placed in strategic location along the canal collect the following data from the environment:
   - Ice thickness
   - Surface temperature
   - Air temperature
   - Snow Accumulation
The sensors send the data and their minimum and maximum values to the Azure IoT HUb which serves as the gateway to the Azure cloud.

Data is forwarded from the Azure Iot Hub to a Stream Analytics job, which aggregates the sensor data and sends it to Cosmos DB for storage and to Blob Storage for historical data analysis.

A web dashboard running on an Azure App Service retrieves the aggregated data from Cosmos DB and displays it in location based cards to give a quick overview of current ice conditions.

Data is also stored in Blob Storage for historical analysis, and  is used by the dashboard to build charts showing trends over time.

*For this project the sensors are simulated using a Python-based sensor simulation script*

### Services Used

- Azure IoT Hub: Serves as the gateway for sensor data to enter the Azure cloud.
- Stream Analytics: Aggregates sensor data and forwards it to storage solutions.
- Cosmos DB: Stores aggregated sensor data for quick retrieval by the web dashboard.
- Blob Storage: Stores historical sensor data for analysis and trend visualization.
- Azure App Service: Hosts the web dashboard for displaying current and historical ice conditions.

## Implementation Overview

### IoT Sensor Simulation
The IoT sensors are simulated using a python script that connects to the Azure IoT Hub and sends sensor data every ten seconds. The script generates random values for ice thickness, surface temperature, air temperature, and snow accumulation, along with their minimum and maximum values. 

The simulation script uses connections strings for 3 devices set up in Azure Iot Hub. The strings are stored in a .env file for secure access.

### Azure IoT Hub Configuration
The Azure IoT Hub was set up using the default configuration on the Free tier. 

After setup 3 devices were created, one for each of the three locations the simulation represents. Each Device has a unique connection string used by the simulation script to send data to the IoT Hub.

### Stream Analytics Job
The Stream Analytics job is configured to use the Azure IoT Hub as its input source and Cosmos DB and Blob Storage as its output destinations. The job includes a query that aggregates the sensor data, calculating average values and rounding them for use in the web dashboard.

```sql
WITH Aggregates AS (
    SELECT
        location,
        System.Timestamp() AS window_end,
        AVG(ice_thickness_cm) AS avg_ice_thickness,
        AVG(surface_temperature_c) AS avg_surface_temperature,
        MIN(ice_thickness_cm) AS min_ice_thickness,
        MAX(ice_thickness_cm) AS max_ice_thickness,
        MIN(surface_temperature_c) AS min_surface_temperature,
        MAX(surface_temperature_c) AS max_surface_temperature,
        MAX(snow_accumulation_cm) AS max_snow_accumulation,
        AVG(external_temperature_c) AS avg_external_temperature,
        COUNT(*) AS reading_count
    FROM [CST8916-Final-Hub]
    TIMESTAMP BY timestamp
    GROUP BY
        location,
        TumblingWindow(Duration(minute, 5))
)

SELECT
    CONCAT(location,'-',CAST(window_end AS nvarchar(max))) AS id,
    location,
    window_end,
    ROUND(avg_ice_thickness, 2) AS avg_ice_thickness,
    ROUND(avg_surface_temperature, 2) AS avg_surface_temperature,
    ROUND(max_snow_accumulation, 2) AS max_snow_accumulation,
    ROUND(avg_external_temperature, 2) AS avg_external_temperature,
    reading_count,

    CASE
        WHEN avg_ice_thickness >= 30
         AND avg_surface_temperature <= -2
            THEN 'Safe'
        WHEN avg_ice_thickness >= 25
         AND avg_surface_temperature <= 0
            THEN 'Caution'
        ELSE 'Unsafe'
    END AS safety_status
INTO [SensorAggregations]
FROM Aggregates

SELECT
    location,
    window_end,
    avg_ice_thickness,
    min_ice_thickness,
    max_ice_thickness,
    avg_surface_temperature,
    min_surface_temperature,
    max_surface_temperature,
    max_snow_accumulation,
    avg_external_temperature,
    reading_count
INTO [historical-data]
FROM Aggregates
```
The query uses a sub query to calculate aggregates for each location within a 5-minute tumbling window. 

The outer query then formats and rounds these aggregates, determines the safety status based on ice thickness and surface temperature, and inserts the results into a Cosmos DB collection. 

The second query selects the unrounded averages, and minimum and maximum values for ice thickness and surface temperature, along with other aggregated metrics, and inserts the results into a separate blob storage account for historical data.

### Cosmos DB Setup
For the database a Cosmos DB for NOSQL account was created to store the agregated sensor data for the location cards in the web dashboard. 

A database called RideauCanalDB was created with a SensorAggregations collection. The collection is connected to the Stram Analytics job to receive the aggregated sensor data in real-time. Stream analytics agregates the data and inserts it into the collection indexed by the location and time of the readings.

The web dashboard retrieves and displays the aggregated sensor data from the SensorAggregations collection and uses the data to dynamically update the location cards with the latest safety status and sensor readings.

### Blob Storage Configuration

A separate blob storage account was set up to store historical sensor data. The Stream Analytics job is configured to output all the data inputed from the IoT hub and the unrounded aggregates into a historical data container where it is organized by date and time. 

The web dashboard uses this historical data to build charts and visualizations, allowing users to analyze trends and patterns in the sensor data over time.

### Web Dashboard
The web dashboard was created using Node.js and Express.js, using a simple html/JavaScript front-end to display the aggregated and historical sensor data. The front end uses azure blob storage and comsosdb packages to connect to and retrieve data from the azure services, and it uses Chart.js to build dynamic charts to visualize data over time.

### Azure App Service Deployment
The web dashboard is hosted on Azure App Service created using the Basic tier. It is configured for continuous deployment from the web dashboard repository, ensuring that updates to the front-end code are automatically reflected in the live deployment.


6. **Repository Links**
   - Link to sensor simulation repository
   - Link to web dashboard repository
   - Link to live dashboard deployment

7. **Video Demonstration**
   - Embedded video or link

8. **Setup Instructions**
   - Prerequisites
   - High-level setup steps
   - Links to detailed setup in component repos

9. **Results and Analysis**
   - Sample outputs and screenshots
   - Data analysis
   - System performance observations

10. **Challenges and Solutions**
    - Technical challenges faced
    - How you solved them

11. **AI Tools Disclosure** (if used)
    - Tools used and how
    - What was AI-generated vs your work

12. **References**
    - Libraries used
    - Other resources