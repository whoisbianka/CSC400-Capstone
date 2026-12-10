# CSC400 Capstone — Pathfinder

Pathfinder is our Flask application for exploring majors and college programs that match their interests.
In our guided chatbot, Gemini identifies interests from the conversation, and Pathfinder matches those interests against our catalog to recommend majors. The chat can also link students directly to a filtered program search. Students can browse majors and programs, save favorites and search filters, and compare programs side by side. Guests can try the chat, and their retained conversation and interests carry over when they sign in.

# Team Members
Bianka Edouard - Worked on Pathfinder’s branding, homepage, Explore pages, comparison table, etc. Improved accessibility and developed interfaces for saved items and program comparison. 

Bryan Begley - Worked with College Score Card dataset, cleaned unavailable data, and distilled dataset to necessary information while preserving as many programs as possible. Created SQL schema and script for populating database based on cleaned dataset.  Configured functions for dynamic SQL querying, integrated them into Flask routes.  Updated database schema and querying functions to support the following features as they were added/changed: saved searches, AI chat, and guest chatlogs. Finalized searching within chat. Changed from listing all search results in chat, to creating link to explorer page. Helped with implementation of Comparison, Favorites, and AI Chat.  Google Cloud project management: deploying cloud SQL instance, creating deployment script, and handling Secret Manager

Jay Turner - Worked on integrating the Gemini chatbot, Personalized major recommendations based on user interests, Integration of college search functionality within the chatbot, Full stack development of chatbot features. 

# Technologies Used
Python and Flask 3.1.3 - Application logic, web routes, and APIs
HTML, CSS, JavaScript, and Jinja - Page templates and browser interactions
PostgreSQL 18 - Local database for the catalog and saved user data
SQLAlchemy 2.x and pg8000 - Database queries and connections
Google Gemini API -Guided chat
Clerk -Account creation and sign-in
Docker Compose - Runs PostgreSQL locally
Google Cloud SQL and Secret Manager - Cloud database and application credentials
Gunicorn 23.x - Production web server

#  Installation Instructions
Install Git, Python 3, Docker with Docker Compose, and the Google Cloud CLI. You’ll also need access to the Google Cloud Secret Manager entries used by the app.
Clone the release branch and install its Python dependencies. These commands are for macOS and Linux.
```bash
git clone --branch Pathfinder-1.0 https://github.com/whoisbianka/CSC400-Capstone.git
cd CSC400-Capstone
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
```
Create a private `.env` file beside `app.py`. Here is what should be in your .env file.

```
INSTANCE_CONNECTION_NAME=<your-project-instance-name>
DATABASE_MODE=cloud
LOCAL_DB_HOST=127.0.0.1
LOCAL_DB_PORT=5433
LOCAL_DB_NAME=capstone_local
LOCAL_DB_USER=python_connection
LOCAL_DB_PASSWORD=local_postgres_password
LOCAL_DB_ADMIN_USER=postgres
LOCAL_DB_ADMIN_PASSWORD=postgres_pw
DB_NAME=<your-cloud-database-name>
DB_IAM=<your-gmail>
DB_USER=<your-cloud-database-user-name>
DB_PASSWORD_SECRET_VERSION=<your-secret-version-path>
GEMINI_MODEL="models/gemini-3.5-flash-lite"
GEMINI_API_KEY_SECRET_VERSION=<your-secret-version-path>
CLERK_SECRET_KEY_SECRET_VERSION=<your-secret-version-path>
CLERK_PUBLISHABLE_KEY_SECRET_VERSION=<your-secret-version-path>
CLERK_AUTHORIZED_PARTIES=http://127.0.0.1:8000,http://localhost:8000
SECRET_KEY_SECRET_VERSION=<your-secret-version-path>
SESSION_COOKIE_SECURE=false
```
Sign in to Google Cloud, start the database, and import the catalog from the CSV files included in the repository.
```bash
gcloud auth application-default login
docker compose up -d --wait
DATABASE_MODE=local python -m database.db_init
```
Run `database.db_init` during first-time setup only. It recreates the application tables and replaces existing data.
## Run locally

```sh
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
# Needed for Cloud SQL IAM / Secret Manager access:
gcloud auth application-default login
python app.py
```

Keep connection settings and Secret Manager version references in the private
.env beside app.py. Never commit credentials. Local PostgreSQL is provided by
Docker; Clerk, Gemini and configured Secret Manager references remain external
services. See [LOCAL_DATABASE.md](LOCAL_DATABASE.md).

# Running the application
From the project directory, run:
```bash
source .venv/bin/activate
docker compose up -d --wait
DATABASE_MODE=local python app.py
```
Open http://127.0.0.1:8000. Choose the guided chat to get major recommendations or open Explore to browse and filter programs. Sign in to save favorites and filters and compare programs.
Press `Ctrl+C` to stop Flask. Run `docker compose down` to stop the local database container.
# Deployment
Database is deployed to Google Cloud SQL, with a dedicated database user given specific permissions for app runtime. Website deployed using Google Cloud Build and Google Cloud Run, default build service account used. Created service account for Google Cloud Run with SQL Client and Secret Manager Accessor permissions. SQL user password and API keys stored in Google Secret Manager.  

Step-by-step guide to deploy the application: 
 

1. Create new Google Cloud project and enable SQL API. Create new Google Cloud SQL instance. Create new database within this instance. Add IAM users and new database user with password. Add database user password to Secret Manager. Get Clerk and Gemini API keys, add them to Secret Manager. Enable Google Cloud Run API. Add new service account with Secret Manager Accessor and Cloud SQL Client permissions.  

 

2. Install Google Cloud CLI. Login using command “gcloud auth application-default login”. Clone Git repository. Create Python virtual environment and install requirements from the requirements.txt file. Using gcloud CLI set default project and enable necessary APIs.  

 

3. In project root add file named “.env” and “cloudrun.env.yaml”. Follow template in README.md file for .env and cloudrun.env.yaml. Substitute your Google Cloud project information. Configure deploy.sh using your specific project information.

cloudrun.env.yaml Template:
DATABASE_MODE: "cloud"
INSTANCE_CONNECTION_NAME: <your-project-instance-name>
DB_NAME: <your-cloud-database-name>
DB_USER: <your-cloud-database-user-name>
PRIVATE_IP: "false"
DB_PASSWORD_SECRET_VERSION: <your-secret-version-path>
GEMINI_API_KEY_SECRET_VERSION: <your-secret-version-path>
CLERK_SECRET_KEY_SECRET_VERSION: <your-secret-version-path>
CLERK_PUBLISHABLE_KEY_SECRET_VERSION: <your-secret-version-path>
SECRET_KEY_SECRET_VERSION: <your-secret-version-path>
GEMINI_MODEL: "models/gemini-3.5-flash-lite"
SESSION_COOKIE_SECURE: "true"
CLERK_AUTHORIZED_PARTIES: http://127.0.0.1:8000,http://localhost:8000
(REPLACE CLERK_AUTHORIZED_PARTIES with gcloud service URL after initial deployment)

 

5. Run deploy script using command “bash deploy.sh” Use gcloud update to add the service URL output after successful deployment as Clerk authorized parties. Navigate to service URL to confirm deployment. 

# Screenshots
<img width="1907" height="898" alt="Screenshot 2026-12-10 153317" src="https://github.com/user-attachments/assets/e50f143b-6a0e-47de-a603-c1f809cc4bf3" />
Program Details page

<img width="1884" height="893" alt="Screenshot 2026-12-10 155056" src="https://github.com/user-attachments/assets/9fd1f668-4b59-41da-931f-70897ef56d0e" />
Explore Programs

<img width="1893" height="900" alt="Screenshot 2026-12-10 155252" src="https://github.com/user-attachments/assets/b4e6c963-ccca-47a6-bb13-2830082010c3" />
Saved Tab
