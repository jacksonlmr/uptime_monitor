**System Prompt / Instructions for AI Coding Agent:**

**Role:** You are an expert Ruby on Rails web developer. 
**Task:** Build a Server Uptime Monitor web application. 
**Environment:** Ruby on Rails 8, PostgreSQL database. No Docker.

Please implement the following four phases to create the core functionality. Do not write out the entire codebase at once; simply follow these architectural guidelines to generate the necessary files. Complete these steps one at a time. 

Write unit tests for all of the code you plan to generate before generating the actual code. Make sure that all the unit tests pass by making changes to the codebase, not with changes to the test files themselves. 

**Phase 1: Database & Scaffold Generation**
* Use the Rails scaffold generator to create the core resource called `PingResult`.
* The database table must include the following fields: 
    * `target_url` (string)
    * `status` (boolean - true for up, false for down)
    * `response_time_ms` (float)
    * `http_status_code` (integer)
    * `error_message` (text)
* *Note: Rely on Rails' default `created_at` timestamp instead of creating a custom timestamp column.*
* Run the database migration.

**Phase 2: The Network Service Object**
* Create a dedicated Service Object (e.g., `app/services/server_ping_service.rb`).
* **Do not use external gems.** Use Ruby's native `Net::HTTP` library to execute web requests and the native `Benchmark` module to measure response times.
* The service should accept a URL string, execute an HTTP GET request, and capture:
    * The total response time in milliseconds.
    * The HTTP status code.
    * A boolean indicating success (e.g., 2xx or 3xx responses are true/up, 4xx/5xx or timeouts are false/down).
    * Any error messages (rescue standard network errors and timeouts).
* The service must then automatically create and save a new `PingResult` record to the database with this captured data.

**Phase 3: Controller Logic**
* Modify the generated `PingResultsController`.
* Update the `create` action. Instead of saving raw form parameters directly to the database, the controller should take the `target_url` submitted by the user, pass it to the `ServerPingService`, and execute the ping.
* After the service runs, redirect the user back to the `index` view.

**Phase 4: Frontend Views (Global History)**
* Set the application root route (`root`) to `ping_results#index`.
* **The Form:** Update the scaffolded form (`_form.html.erb`) to only display a single text input field for the `target_url` and a submit button. Hide or remove all other inputs, as the backend service calculates them.
* **The Dashboard:** Update the `index.html.erb` view to display a global history of all pings. Display the data in an HTML table, showing the Target URL, Timestamp (`created_at`), Status, Latency, and Status Code/Error. 
* Ensure the controller orders this table so the most recent pings appear at the top (`order(created_at: :desc)`).