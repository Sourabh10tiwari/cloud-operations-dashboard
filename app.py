from flask import Flask, render_template, jsonify

app = Flask(__name__)


@app.route("/")
def home():
    return render_template("index.html")


@app.route("/health")
def health():
    return jsonify({
        "status": "healthy",
        "application": "Cloud Operations Dashboard"
    })


@app.route("/api/status")
def status():
    return jsonify({
        "application": "Cloud Operations Dashboard",
        "status": "operational",
        "environment": "local"
    })


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=False)