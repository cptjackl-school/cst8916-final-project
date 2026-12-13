
# Rideau Canal Monitoring System
The Rideau Canal Monitoring System is designed to track and analyze environmental conditions along the Rideau Canal using IoT sensors, Azure cloud services, and a web dashboard for real-time monitoring and data visualization.

## Student Information

- **Name:** Jack Loder
- **Student ID:** 040829366
- **Course:** CST8916 - Fall 2026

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

## Repository Links
  - [Sensor Simulation Repository](https://github.com/cptjackl-school/rideau-canal-sensor-simulation.git)
  - [Web Dashboard Repository](https://github.com/cptjackl-school/rideau-canal-dashboard.git)
  - [Live Dashboard Deployment](https://cst8916-final-app-e7eve0c4fde0hndr.canadacentral-01.azurewebsites.net/)

## Video Demonstration

[Video Demonstration](https://youtu.be/tH6c0Xh6FHA)

## Setup Instructions

All Azure resources for this project were created and configured through the **Azure portal**. Azure CLI is not required.

### Prerequisites

- An Azure subscription with permission to create resources
- A resource group in the Canada Central region (or another supported region)
- Python 3 and `pip` installed for the sensor simulator
- Node.js and `npm` installed for the web dashboard
- Git installed
- A GitHub account for the two component repositories and App Service deployment

### 1. Create the Azure IoT Hub

1. In the Azure portal, select **Create a resource**, search for **IoT Hub**, and select **Create**.
2. Select the resource group, choose a region, and use a unique hub name such as `CST8916-Final-Hub`.
3. Select the **Free F1** tier if available and complete the deployment.
4. Open the new IoT Hub and select **Devices** under **Device management**.
5. Add the three devices used by this project: `dows-lake-sensor`, `fifth-avenue-sensor`, and `nac-sensor`.
6. Open each device and copy its primary connection string. Store the three connection strings in the sensor simulator's local `.env` file; do not commit them to GitHub.
7. Clone the sensor simulator repository, follow its installation and configuration instructions, and run the simulator. It sends JSON readings for all three locations every 10 seconds.

### 2. Create the Cosmos DB Account

1. In the Azure portal, create an **Azure Cosmos DB for NoSQL** account in the same resource group.
2. Select the desired region and capacity mode, then create the account.
3. Open **Data Explorer** and create a database named `RideauCanalDB`.
4. In that database, create a container named `SensorAggregations` with `/location` as the partition key.
5. Copy the Cosmos DB endpoint and primary key for the dashboard configuration. Keep the credentials out of source control.

### 3. Create the Blob Storage Account

1. Create an Azure **Storage account** in the project resource group and region.
2. Use the **Standard** performance tier and a locally redundant storage option if sufficient for the assignment.
3. After deployment, open **Data storage > Containers** in the storage account.
4. Create a private container named `historical-data`.
5. Retain the storage account name and connection string or access key for the Stream Analytics output and dashboard configuration.

### 4. Create and Configure the Stream Analytics Job

1. In the Azure portal, create a **Stream Analytics job** in the same resource group and region. Select the cloud hosting environment and an appropriate streaming-unit value (one unit is sufficient for this simulation).
2. Open the job and add an **Input**:
   - Type: `IoT Hub`
   - Input alias: `CST8916-Final-Hub`
   - Select the IoT Hub created in step 1
   - Consumer group: `$Default` unless a separate consumer group was created
   - Event serialization: `JSON` with `UTF8` encoding
3. Add a Cosmos DB **Output**:
   - Output alias: `SensorAggregations`
   - Database: `RideauCanalDB`
   - Container: `SensorAggregations`
   - Document ID: `id`
4. Add a Blob Storage/ADLS Gen2 **Output**:
   - Output alias: `historical-data`
   - Storage account: the account created in step 3
   - Container: `historical-data`
   - Path pattern: `aggregations/{date}/{time}`
   - Format: JSON with line-separated records
5. Open the job's **Query** page and paste the query from [stream-analytics/query.sql](stream-analytics/query.sql).
6. Confirm that the input and output aliases in the query exactly match the configured aliases, then save the query and test the connections.
7. Start the job with the **Now** option. Ensure the simulator is sending events and verify that five-minute results appear in both storage destinations.

### 5. Set Up and Run the Web Dashboard

1. Clone the [web dashboard repository](https://github.com/cptjackl-school/rideau-canal-dashboard).
2. Install the dependencies and create a local `.env` file using the repository's `.env.example` as a guide.
3. Add the Cosmos DB and Blob Storage connection settings required by the dashboard. Do not commit `.env` or any connection strings.
4. Run the application locally and confirm that it displays the latest data for Dow's Lake, Fifth Avenue, and NAC, including safety badges and historical charts.
5. Confirm that the dashboard refreshes its live data every 30 seconds.

### 6. Create and Deploy to Azure App Service

1. In the Azure portal, create a **Web App** and select the project's resource group and region.
2. Choose a Node.js runtime and the **Basic** App Service plan used for this project (or a compatible available plan).
3. After deployment, open **Environment variables** under the Web App's **Settings**.
4. Add the same Cosmos DB and Blob Storage settings used locally, with their production connection values. Save and restart the app so the settings take effect.
5. Under **Deployment Center**, connect the App Service to the web dashboard GitHub repository and select the main branch.
6. Complete the deployment and open the App Service's default URL to verify the dashboard loads.
7. Keep the Stream Analytics job and sensor simulator running, then confirm that new data reaches Cosmos DB, updates the location cards, and remains available in Blob Storage for historical charts.

### Detailed Component Setup

- [Sensor simulator installation, configuration, and usage](https://github.com/cptjackl-school/rideau-canal-sensor-simulation/blob/main/README.md)
- [Web dashboard installation, API, environment configuration, and Azure deployment](https://github.com/cptjackl-school/rideau-canal-dashboard/blob/main/README.md)

9. **Results and Analysis**
   - Sample outputs and screenshots
   - Data analysis
   - System performance observations

## Results and Analysis

The end-to-end pipeline was successfully demonstrated from simulated sensor readings through Azure IoT Hub, Stream Analytics, Cosmos DB, Blob Storage, and the local and deployed dashboards.

### Sample Outputs and Screenshots

| Pipeline Stage | Evidence | Observed Result |
| --- | --- | --- |
| IoT devices | ![IoT Hub devices](screenshots/01-iot-hub-devices.png) | Three enabled IoT devices were registered: `dows-lake-sensor`, `fifth-avenue-sensor`, and `nac-sensor`. |
| Sensor ingestion | ![IoT Hub metrics](screenshots/02-iot-hub-metrics.png) | IoT Hub received messages throughout the monitored period. The selected 24-hour view reported a maximum total of approximately `2.59k` messages. |
| Stream processing | ![Stream Analytics query](screenshots/03-stream-analytics-query.png) | The query editor shows five-minute tumbling-window aggregation, safety-status calculation, Cosmos DB output, and Blob Storage output. |
| Processing state | ![Stream Analytics running](screenshots/04-stream-analytics-running.png) | The job was in the **Running** state with a sub-second watermark delay and no backlog. The screenshot recorded `201` input events, `66` output events, an average watermark delay of `395.55 ms`, and zero backlogged input events. |
| Live application data | ![Cosmos DB data](screenshots/05-cosmos-db-data.png) | Cosmos DB contains separate aggregation documents for all three locations. The sample document contains the location, window end, rounded averages, calculated safety status, and reading count. |
| Historical archive | ![Blob Storage data](screenshots/06-blob-storage-files.png) | JSON line-separated aggregation records were archived under `aggregations/2026-12-12/23-50/`. The file contains records for Dow's Lake, NAC, and Fifth Avenue. |
| Local dashboard | ![Local dashboard](screenshots/07-dashboard-local.png) | The local dashboard displayed all three location cards and one-hour historical charts for ice thickness, temperatures, and snow accumulation. |
| Azure deployment | ![Azure dashboard](screenshots/08-dashboard-azure.png) | The App Service deployment displayed the same live readings and historical charts as the local dashboard. |

### Data Analysis

The latest dashboard sample showed the following location results:

| Location | Ice Thickness | Surface Temperature | External Temperature | Snow Accumulation | Safety Status |
| --- | ---: | ---: | ---: | ---: | --- |
| Dow's Lake | 28.2 cm | -1.46 °C | -4.84 °C | 6.1 cm | Caution |
| Fifth Avenue | 25.06 cm | -0.50 °C | -4.10 °C | 10.1 cm | Caution |
| NAC | 31.98 cm | -4.06 °C | -5.98 °C | 8.1 cm | Safe |

The safety classifications match the implemented rules. NAC was marked Safe because its average ice thickness was at least 30 cm and its average surface temperature was at or below -2 °C. Dow's Lake and Fifth Avenue met the Caution criteria because neither met both requirements for Safe, but both had at least 25 cm of ice and a surface temperature at or below 0 °C.


### System Performance Observations

- The dashboard successfully retrieved the latest document for each location and displayed three readings together.
- The Stream Analytics monitoring page showed an average watermark delay of `395.55 ms`, indicating that the captured workload was processed close to its event time.
- There were `201` input events and `66` output events in the monitoring snapshot. The smaller output total is expected because Stream Analytics groups several raw messages into five-minute aggregates for each location.
- No backlogged input events were reported, and the job remained in the Running state during the screenshot.
- Resource use was low for this three-device test: the displayed CPU sample was approximately `0.265%`, and the job's memory utilization was approximately `6.70%` for the captured interval.


## Challenges and Solutions

Had a lot of data conversion errors initially when trying to insert data in Cosmos DB from the AzureStreaming Analytics service. The portal view was not clear about why the errors occured or even that there were errors at all, it just wasnt running. Eventually I found the front page chart for errors that defined them as conversion errors, but no details about what fields were causing the errors. I tried the AI chat Observability Tool to diagnose the issue but honestly it was pretty incompeetent, and could only tell me that the issue was a data conversion problem. After coming through the blades on the qeury editor I finally found a error message that identified the timestamp field as the issue. Once I corrected the timestamp format in the simulator, the data started flowing correctly into Cosmos DB.

## AI Tools Disclosure
Development was assisted by Copilot. Broadly used in researching Azure solutions and troubleshooting.

Specific uses:
 - Python Simulation
    - Generating data for simulated sensor readings

 - Web Dashboard
    - CSS assistance for positioning elements
    - Express.js server routing and logic for blob storage integration
    - Chart.js initial setup
 
 - Documentation
    - Setup instructions for the project components


## References

### Libraries and Resources Used
Simulation Component:
- python-dotenv
- azure-iot-device

Web Dashboard Component:
- node.js
- @azure/cosmos
- @azure/storage-blob
- dotenv
- express
- chart.js

