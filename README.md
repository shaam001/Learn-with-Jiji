# Learn with Jiji - AI Learning Companion Backend

This project is the backend service for **Learn with Jiji**, an AI-driven learning companion designed to help users find educational resources (Videos, PPTs, PDFs) about AI topics.

It is built with **Node.js (Express)** and uses **Supabase** for the database, authentication infrastructure, and row-level security.

---

## Tech Stack
* **Runtime:** Node.js
* **Framework:** Express.js
* **Database:** Supabase
* **Security:** Supabase RLS (Row Level Security)

---

## How to Run

### 1. Prerequisites
* Node.js v14 or higher installed.
* A Supabase project.

### 2. Installation
Clone the repository and install dependencies:

```bash
git clone https://github.com/shaam001/Learn-with-Jiji
cd Learn-with-Jiji
cd backend
npm install
```

### Environment Configuration
Create a .env file in the root directory and add your Supabase credentials:

```
PORT=3000
SUPABASE_URL=https://<your-project-id>.supabase.co
SUPABASE_SERVICE_ROLE_KEY=<your-service-role-secret-key>
```

Note: You can find these keys in your Supabase Dashboard under Project Settings > API.

### Database Setup
To set up the schema and seed data:

- Go to the SQL Editor in your Supabase Dashboard.

- Copy the contents of the database_schema.sql file from the project folder.

**Click Run.**

- This creates the profiles, resources, and queries tables.

- It enables RLS (Row Level Security).

- It inserts sample learning content and a Mock Test User.

### Start the Server
```Bash
npm run dev
```
The server will start at http://localhost:3000.


### API Endpoints
[POST] `(http://localhost:3000/ask-jiji)`
- The main endpoint to process user queries. It searches the database for relevant content and logs the interaction.

**Request Body:**

```JSON
{
  "query": "Explain RAG",
  "user_id": "a0eebc99-9c0b-4ef8-bb6d-6bb9bd380a11" 
}
```
Note: If user_id is omitted, the backend defaults to the mock test user ID.


## Architecture: Auth & RLS
This backend ensures security and data integrity through Supabase Row Level Security (RLS).

**Database Level (RLS):**

- profiles: Users can only view their own profile data (auth.uid() = id).

- queries: Users can only view their own history. A specific policy ("Allow backend to insert queries") allows the application to log user queries securely.

- resources: Configured to be readable by all authenticated users.

**Application Level:**

- The backend uses the Service Role Key to perform privileged actions (like searching resources and logging queries for any user) while maintaining a strict schema structure.

- In a full production frontend flow, the user's JWT would be passed to respect strict user-level permissions. For this assignment, the backend acts as a secure gateway.

## Future Improvements
- I would implement Vector Embeddings (pgvector) for the search logic.

- Current State: The app uses SQL ILIKE pattern matching. This relies on exact keyword matches (e.g., "RAG" matches "RAG").

- Improvement: By generating embeddings for resource descriptions and user queries using an AI model, the system could perform Semantic Search. This would allow Jiji to understand that a user asking about "learning from external data" is actually looking for "RAG", even if they don't use the exact keyword.
