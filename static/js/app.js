
async function updateDashboard() {
    try {
        // Check application health
        const healthResponse = await fetch("/health");
        const healthData = await healthResponse.json();

        const isHealthy = healthResponse.ok && healthData.status === "healthy";

        document.getElementById("health-status").textContent =
            isHealthy ? "Healthy" : "Unhealthy";

        document.getElementById("flask-status").textContent =
            isHealthy ? "Running" : "Unavailable";

        document.getElementById("endpoint-status").textContent =
            healthResponse.ok ? "Available" : "Unavailable";

        // Check application status
        const statusResponse = await fetch("/api/status");
        const statusData = await statusResponse.json();

        document.getElementById("app-status").textContent =
            statusResponse.ok ? statusData.status : "Unavailable";

        document.getElementById("activity-status").textContent =
            isHealthy ? "Backend health check successful" : "Health check failed";

        // Update last checked time
        document.getElementById("last-updated").textContent =
            "Last checked: " + new Date().toLocaleTimeString();

    } catch (error) {
        document.getElementById("health-status").textContent = "Error";
        document.getElementById("app-status").textContent = "Unavailable";
        document.getElementById("flask-status").textContent = "Unavailable";
        document.getElementById("endpoint-status").textContent = "Unavailable";
        document.getElementById("activity-status").textContent =
            "Unable to connect to backend";

        console.error("Dashboard update failed:", error);
    }
}

// Initial check
updateDashboard();

// Refresh every 10 seconds
setInterval(updateDashboard, 10000);
