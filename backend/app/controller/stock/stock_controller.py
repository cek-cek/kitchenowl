from flask import jsonify, Blueprint
from flask_jwt_extended import jwt_required
from app.helpers import validate_args, authorize_household
from app.models import Item, StockItem
from app.errors import NotFoundRequest, InvalidUsage
from .schemas import UpsertStockItem

stockHousehold = Blueprint("stock", __name__)


@stockHousehold.route("", methods=["GET"])
@jwt_required()
@authorize_household()
def getStockItems(household_id):
    items = StockItem.all_from_household(household_id)
    return jsonify([s.obj_to_dict() for s in items])


@stockHousehold.route("/<int:item_id>", methods=["POST"])
@jwt_required()
@authorize_household()
@validate_args(UpsertStockItem)
def upsertStockItem(args, household_id, item_id):
    item = Item.find_by_id(item_id)
    if not item:
        raise NotFoundRequest()
    if item.household_id != household_id:
        raise InvalidUsage()
    stock_item = StockItem.find_by_ids(household_id, item_id)
    if not stock_item:
        stock_item = StockItem(household_id=household_id, item_id=item_id)
    if "amount" in args:
        stock_item.amount = args["amount"]
    if "unit" in args:
        stock_item.unit = args["unit"]
    stock_item.save()
    return jsonify(stock_item.obj_to_dict())


@stockHousehold.route("/<int:item_id>", methods=["DELETE"])
@jwt_required()
@authorize_household()
def removeStockItem(household_id, item_id):
    stock_item = StockItem.find_by_ids(household_id, item_id)
    if not stock_item:
        raise NotFoundRequest()
    stock_item.delete()
    return jsonify({"msg": "DONE"})
