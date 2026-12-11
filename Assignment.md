# CST8916 - Final Project Assignment

## Real-time Monitoring System for Rideau Canal Skateway

**Course:** CST8916 - Remote Data and Real-time Applications  
**Weight:** 25% of final grade  

---

## Project Overview

The Rideau Canal Skateway, a historic and world-renowned attraction in Ottawa, needs constant monitoring to ensure skater safety. You have been hired by the National Capital Commission (NCC) to build a **real-time data streaming and visualization system**.

### System Requirements

Your system must:

1. **Simulate IoT sensors** at three locations (Dow's Lake, Fifth Avenue, NAC) monitoring:
   - Ice Thickness (cm)
   - Surface Temperature (°C)
   - Snow Accumulation (cm)
   - External Temperature (°C)

2. **Process data in real-time** using Azure Stream Analytics with 5-minute aggregation windows

3. **Store processed data** in Azure Cosmos DB for fast access

4. **Archive historical data** in Azure Blob Storage

5. **Display live data** through a web dashboard hosted on Azure App Service

---

## Architecture Components

```
IoT Sensors (Simulated) → Azure IoT Hub → Azure Stream Analytics
                                                    ↓
                                          ┌─────────┴─────────┐
                                          ↓                   ↓
                                   Azure Cosmos DB    Azure Blob Storage
                                          ↓
                                   Web Dashboard
                                (Azure App Service)
```

### Required Azure Services

- **Azure IoT Hub** - Data ingestion from sensors
- **Azure Stream Analytics** - Real-time data processing
- **Azure Cosmos DB** - NoSQL database for dashboard queries
- **Azure Blob Storage** - Historical data archival
- **Azure App Service** - Web dashboard hosting

---

## Technical Specifications

### 1. IoT Sensor Simulation

- **Language:** Python (This is just a recommendation, you can use any programming language or framework)
- **Frequency:** Send data every 10 seconds
- **Locations:** Three devices (one per location)
- **Data Format:** JSON with timestamp

### 2. Stream Analytics Processing

- **Window Type:** 5-minute tumbling windows
- **Aggregations Required:**
  - Average ice thickness
  - Min/Max ice thickness
  - Average surface temperature
  - Min/Max surface temperature
  - Maximum snow accumulation
  - Average external temperature
  - Reading count
- **Safety Status Logic:**
  - **Safe:** Ice ≥ 30cm AND Surface Temp ≤ -2°C
  - **Caution:** Ice ≥ 25cm AND Surface Temp ≤ 0°C
  - **Unsafe:** All other conditions

### 3. Data Storage

**Cosmos DB:**
- Database: `RideauCanalDB`
- Container: `SensorAggregations`
- Partition Key: `/location`
- Document ID: `{location}-{timestamp}`

**Blob Storage:**
- Container: `historical-data`
- Path Pattern: `aggregations/{date}/{time}`
- Format: JSON (line separated)

### 4. Web Dashboard

- **Backend:** Node.js with Express (This is just a recommendation, you can use any programming language or framework)
- **Database SDK:** `@azure/cosmos`
- **Frontend:** HTML/CSS/JavaScript with Chart.js (This is just a recommendation, you can use any programming language or framework)
- **Features Required:**
  - Real-time data display (3 location cards)
  - Safety status badges
  - Auto-refresh (every 30 seconds)
  - Historical trend charts (last hour)
  - Overall system status

---

## Submission Requirements

### Three GitHub Repositories Required

You must create and submit **THREE separate GitHub repositories**:

#### 1. **Documentation Repository** (Main Submission)

**Repository Name:** `rideau-canal-monitoring` or `cst8916-final-project`

```
rideau-canal-monitoring/
├── README.md                    # Comprehensive project documentation
├── architecture/
│   ├── architecture-diagram.png
├── screenshots/
│   ├── 01-iot-hub-devices.png
│   ├── 02-iot-hub-metrics.png
│   ├── 03-stream-analytics-query.png
│   ├── 04-stream-analytics-running.png
│   ├── 05-cosmos-db-data.png
│   ├── 06-blob-storage-files.png
│   ├── 07-dashboard-local.png
│   ├── 08-dashboard-azure.png
├── stream-analytics/
│   └── query.sql              # Your Stream Analytics query
└── LINKS.md                   # Links to other two repos and video
```

#### 2. **Sensor Simulation Repository**

**Repository Name:** `rideau-canal-sensor-simulation`

Example strucutre (`Python`)

```
rideau-canal-sensor-simulation/
├── README.md                  # Setup and usage instructions
├── sensor_simulator.py        # Main simulation script
├── requirements.txt           # Python dependencies
├── .env.example              # Example environment variables
├── .gitignore
└── config/
    └── sensor_config.json    # Optional: sensor configuration
```

#### 3. **Web Dashboard Repository**

**Repository Name:** `rideau-canal-dashboard`

Example strucutre


```
rideau-canal-dashboard/
├── README.md                  # Setup and deployment instructions
├── server.js                  # Node.js backend server
├── package.json              # Node dependencies
├── package-lock.json
├── .env.example              # Example environment variables
├── .gitignore
├── public/
│   ├── index.html
│   ├── styles.css
│   └── app.js
└── docs/
    └── api-documentation.md  # API endpoints documentation
```

### Repository Links Document

Create a `LINKS.md` file in your **main documentation repository**:

```markdown
# Project Repository Links

## Student Information
- **Name:** Your Full Name
- **Student ID:** 123456789
- **Course:** CST8916 - Fall 2025

## Repository Links

### 1. Main Documentation Repository
- **URL:** https://github.com/yourusername/rideau-canal-monitoring
- **Description:** Complete project documentation, architecture, screenshots, and guides

### 2. Sensor Simulation Repository
- **URL:** https://github.com/yourusername/rideau-canal-sensor-simulation
- **Description:** IoT sensor simulator code

### 3. Web Dashboard Repository
- **URL:** https://github.com/yourusername/rideau-canal-dashboard
- **Description:** Web dashboard application

## Demo

- **Video Demo:** [YouTube]

```

### Main Documentation Repository README.md

Your **main documentation repository** README.md must include:

1. **Project Title and Description**
   - Clear project title
   - Brief description of the monitoring system

2. **Student Information**
   - Your name and student ID
   - Links to all three repositories

3. **Scenario Overview**
   - Problem statement
   - System objectives

4. **System Architecture**
   - Architecture diagram (in `architecture/` folder)
   - Data flow explanation
   - Azure services used

5. **Implementation Overview**
   - Brief description of each component:
     - IoT Sensor Simulation (link to repo)
     - Azure IoT Hub configuration
     - Stream Analytics job (include query)
     - Cosmos DB setup
     - Blob Storage configuration
     - Web Dashboard (link to repo)
     - Azure App Service deployment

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

### Sensor Simulation Repository README.md

The **sensor simulation repository** README.md must include:

1. **Overview**
   - What the simulator does
   - Technologies used (Python, Azure IoT SDK)

2. **Prerequisites**
3. **Installation**
4. **Configuration**
5. **Usage**
6. **Code Structure**
   - Main components explained
   - Key functions
7. **Sensor Data Format**
   - JSON schema
   - Example output
8. **Troubleshooting**
   - Common issues and fixes

### Web Dashboard Repository README.md

The **web dashboard repository** README.md must include:

1. **Overview**
   - Dashboard features
   - Technologies used

2. **Prerequisites**
3. **Installation**
4. **Configuration**
5. **API Endpoints**
   - List all endpoints with descriptions
   - Example requests/responses
7. **Deployment to Azure App Service**
   - Step-by-step deployment guide
   - Configuration settings
8. **Dashboard Features**
   - Real-time updates
   - Charts and visualizations
   - Safety status indicators
9. **Troubleshooting**
   - Common issues and fixes

### Required Screenshots
Provide clear, annotated screenshots showing:

1. IoT Hub with 3 registered devices
2. IoT Hub metrics showing messages received
3. Stream Analytics query editor with your query
4. Stream Analytics job in "Running" state
5. Cosmos DB Data Explorer with sample documents
6. Blob Storage container with archived files
7. Dashboard running locally (showing live data)
8. Dashboard deployed on Azure App Service

### Required Video Demo

Create a **10-minute maximum** video demonstration showing:

**Required Content:**
1. **Introduction (1 min)**
   - Your name and project title
   - Brief overview of the scenario

2. **System Architecture (1-2 min)**
   - Walk through your architecture diagram
   - Explain data flow from sensors to dashboard

3. **Live System Demonstration (5-6 min)**
   - Show sensor simulator running and sending data
   - Navigate Azure Portal showing:
     - IoT Hub receiving messages
     - Stream Analytics job processing data
     - Cosmos DB with live data
     - Blob Storage with archived files
   - Show your live dashboard:
     - Real-time data updates
     - Safety status indicators
     - Historical charts
     - Auto-refresh functionality

4. **Code Walkthrough (2-3 min)**
   - Brief overview of key code components:
     - Sensor simulation script
     - Stream Analytics query
     - Dashboard API endpoints
   - You don't need to explain every line, just highlight important parts

5. **Conclusion (30 sec)**
   - Challenges faced and how you solved them
   - One thing you learned

**Technical Requirements:**
- **Duration:** Maximum 10 minutes (strictly enforced)
- **Audio:** Clear narration required (no background music needed)
- **Include:** Video link in your README.md
---

## Evaluation Rubric

| Category | Weight | Criteria |
|----------|--------|----------|
| **Pipeline Implementation** | 40% | • IoT sensors functional (8%)<br>• Stream Analytics processing correctly (12%)<br>• Cosmos DB storing data (8%)<br>• Blob Storage archiving (4%)<br>• Dashboard displaying data (8%) |
| **Documentation** | 25% | • README completeness (10%)<br>• Architecture diagram (5%)<br>• Usage instructions (5%)<br>• Code comments (5%) |
| **Video Demonstration** | 15% | • Clear presentation (5%)<br>• System walkthrough (5%)<br>• Technical depth (3%)<br>• Time management (2%) |
| **Dashboard & Visualization** | 10% | • Real-time updates (4%)<br>• Charts functionality (3%)<br>• UI/UX design (3%) |
| **Deployment** | 5% | • Successfully deployed to Azure App Service |
| **Results & Analysis** | 5% | • Data analysis (3%)<br>• Reflection and insights (2%) |


## AI Tools Policy

### Permitted Use

You **may use** generative AI tools (ChatGPT, GitHub Copilot, etc.) for:
- Code generation and debugging
- Understanding concepts
- Writing documentation
- Troubleshooting errors

### Requirements

If you use AI tools, you **must**:

1. **Disclose usage** in your README.md:
   ```markdown
   ## AI Tools Used
   - **Tool:** ChatGPT / GitHub Copilot / etc.
   - **Purpose:** Code generation, debugging, documentation
   - **Extent:** Describe what was AI-generated vs. your own work
   ```

2. **Understand the code** - You must be able to explain every line
3. **Critically evaluate** - Verify accuracy and relevance
4. **Original work** - Final submission must reflect your understanding

### Prohibited

- Submitting AI-generated work as your own without modification
- Not disclosing AI usage
- Using AI without understanding the output


---

## Frequently Asked Questions

**Q: Why do I need three separate repositories?**  
A: This mirrors real-world development practices where different components are managed separately. It also makes your portfolio more professional and demonstrates version control skills.

**Q: Can I use one repository with folders instead?**  
A: No, you must create three separate repositories as specified. This is a requirement.

**Q: Do all repositories need to be public?**  
A: Yes, or you must add your instructor (mohamer@algonquincollege.com) as a collaborator if you prefer private repos.

**Q: Which repository link do I submit on Brightspace?**  
A: Submit the link to your **main documentation repository**. The LINKS.md file in that repo will have links to the other two.

**Q: Can I use Azure Free Tier?**  
A: Yes! All required services have free tiers sufficient for this project.

**Q: What if my dashboard doesn't update in real-time?**  
A: Ensure Cosmos DB has data, check your refresh interval, verify API endpoints.

**Q: Can I work with a partner?**  
A: No, this is an individual project. Each student must have their own three repositories.

**Q: Can I use a different database?**  
A: No, you must use Azure Cosmos DB as specified.

**Q: How long should my sensor simulator run?**  
A: Run it for at least 30 minutes to generate sufficient data for testing.

**Q: What if I can't deploy to Azure App Service?**  
A: Document the issue, provide local screenshots, and you'll receive partial credit.

**Q: Can my video be longer than 10 minutes?**  
A: No, the 10-minute limit is strictly enforced. Videos over 10 minutes will have marks deducted.

**Q: Where should I upload my video?**  
A: YouTube (unlisted)

**Q: Do I need to show my face in the video?**  
A: No, screen recording with voiceover narration is sufficient. However, you must narrate and explain.

**Q: Should each repository have its own .gitignore?**  
A: Yes! Each repository should have an appropriate .gitignore file (especially to exclude .env files and node_modules).

---

## Good Luck! 🚀

This project demonstrates real-world skills in cloud computing, IoT, real-time data processing, and web development. Take your time, follow the guide, and build something you're proud to show in your portfolio!