import os

from flask import Flask, jsonify

app = Flask(__name__)

TICKETS = [
    {"id": 1, "titre": "Imprimante en panne", "statut": "ouvert"},
    {"id": 2, "titre": "Mot de passe oublié", "statut": "résolu"},
    {"id": 3, "titre": "Accès VPN impossible", "statut": "en cours"},
]


@app.route("/health")
def health():
    return jsonify({"status": "ok"})


@app.route("/version")
def version():
    return jsonify({
        "version": "1.0.0",
        "commit": os.environ.get("APP_COMMIT", "dev"),
    })


@app.route("/tickets")
def tickets():
    return jsonify(TICKETS)


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8000)