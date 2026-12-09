from app import app


def test_health_repond_200():
    client = app.test_client()
    reponse = client.get("/health")
    assert reponse.status_code == 200
    assert reponse.get_json() == {"status": "ok"}


def test_tickets_renvoie_une_liste_de_tickets():
    client = app.test_client()
    reponse = client.get("/tickets")
    assert reponse.status_code == 200
    tickets = reponse.get_json()
    assert isinstance(tickets, list)
    assert len(tickets) > 0
    assert {"id", "titre", "statut"} <= set(tickets[0].keys())


def test_url_inconnue_renvoie_404():
    client = app.test_client()
    reponse = client.get("/n-existe-pas")
    assert reponse.status_code == 404