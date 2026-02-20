import pytest


def stock_url(household_id, item_id=None):
    base = f"/api/household/{household_id}/stock"
    return f"{base}/{item_id}" if item_id is not None else base


def stock_status_url(recipe_id, household_id):
    return f"/api/recipe/{recipe_id}/stock-status?household_id={household_id}"


# ── GET empty ─────────────────────────────────────────────────────────────────


def test_get_empty_stock(user_client_with_household, household_id):
    response = user_client_with_household.get(stock_url(household_id))
    assert response.status_code == 200
    assert response.get_json() == []


# ── POST (upsert) ─────────────────────────────────────────────────────────────


def test_add_stock_item_with_amount(user_client_with_household, household_id, item_id):
    response = user_client_with_household.post(
        stock_url(household_id, item_id),
        json={"amount": 2.5, "unit": "kg"},
    )
    assert response.status_code == 200
    data = response.get_json()
    assert data["amount"] == 2.5
    assert data["unit"] == "kg"
    assert data["household_id"] == household_id
    assert data["item"]["id"] == item_id


def test_add_stock_item_binary(user_client_with_household, household_id, item_id):
    """POST with no body → amount stays null (binary in-stock mode)."""
    response = user_client_with_household.post(
        stock_url(household_id, item_id),
        json={},
    )
    assert response.status_code == 200
    data = response.get_json()
    assert data["amount"] is None
    assert data["household_id"] == household_id


def test_update_stock_item(user_client_with_household, household_id, item_id):
    """POST twice should update the existing entry, not create a second one."""
    user_client_with_household.post(
        stock_url(household_id, item_id),
        json={"amount": 1.0, "unit": "kg"},
    )
    response = user_client_with_household.post(
        stock_url(household_id, item_id),
        json={"amount": 5.0, "unit": "g"},
    )
    assert response.status_code == 200
    data = response.get_json()
    assert data["amount"] == 5.0
    assert data["unit"] == "g"

    # Only one entry in the list
    list_resp = user_client_with_household.get(stock_url(household_id))
    assert len(list_resp.get_json()) == 1


# ── GET after adding ──────────────────────────────────────────────────────────


def test_get_stock_items(user_client_with_household, household_id, item_id):
    user_client_with_household.post(
        stock_url(household_id, item_id),
        json={"amount": 3.0, "unit": "L"},
    )
    response = user_client_with_household.get(stock_url(household_id))
    assert response.status_code == 200
    data = response.get_json()
    assert len(data) == 1
    assert data[0]["item"]["id"] == item_id


# ── DELETE ────────────────────────────────────────────────────────────────────


def test_remove_stock_item(user_client_with_household, household_id, item_id):
    user_client_with_household.post(stock_url(household_id, item_id), json={})
    response = user_client_with_household.delete(stock_url(household_id, item_id))
    assert response.status_code == 200

    list_resp = user_client_with_household.get(stock_url(household_id))
    assert list_resp.get_json() == []


def test_remove_nonexistent_stock_item(user_client_with_household, household_id, item_id):
    response = user_client_with_household.delete(stock_url(household_id, item_id))
    assert response.status_code == 404


# ── Recipe stock-status ───────────────────────────────────────────────────────


def test_recipe_stock_status_in_stock(
    user_client_with_household, household_id, recipe_with_items
):
    """Item added to stock → stock-status endpoint reports in_stock: true."""
    # Retrieve the item ID used in the recipe
    response = user_client_with_household.get(
        f"/api/household/{household_id}/recipe/{recipe_with_items}"
    )
    assert response.status_code == 200
    recipe_data = response.get_json()
    recipe_item_id = recipe_data["items"][0]["id"]

    # Add the item to stock
    user_client_with_household.post(stock_url(household_id, recipe_item_id), json={})

    # Check stock status
    response = user_client_with_household.get(
        stock_status_url(recipe_with_items, household_id)
    )
    assert response.status_code == 200
    statuses = response.get_json()
    assert len(statuses) == 1
    assert statuses[0]["id"] == recipe_item_id
    assert statuses[0]["in_stock"] is True


def test_recipe_stock_status_not_in_stock(
    user_client_with_household, household_id, recipe_with_items
):
    """No stock entry → stock-status reports in_stock: false."""
    response = user_client_with_household.get(
        stock_status_url(recipe_with_items, household_id)
    )
    assert response.status_code == 200
    statuses = response.get_json()
    assert len(statuses) == 1
    assert statuses[0]["in_stock"] is False


# ── Cross-household isolation ─────────────────────────────────────────────────


def test_cross_household_access_blocked(
    user_client_with_household, household_id, item_id, admin_client, household_name
):
    """POST with an item that belongs to a different household should return 400."""
    # Create a second household (admin owns it)
    response = admin_client.get("/api/user")
    assert response.status_code == 200
    admin_id = response.get_json()["id"]

    response = admin_client.post(
        "/api/household", json={"name": "other_household", "member": [admin_id]}
    )
    assert response.status_code == 200
    other_household_id = response.get_json()["id"]

    # item_id belongs to household_id, not other_household_id
    response = user_client_with_household.post(
        stock_url(other_household_id, item_id),
        json={},
    )
    # Either 400 (item not in this household) or 403 (not a member)
    assert response.status_code in (400, 403)
