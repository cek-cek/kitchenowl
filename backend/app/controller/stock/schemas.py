from marshmallow import fields, Schema, EXCLUDE


class UpsertStockItem(Schema):
    class Meta:
        unknown = EXCLUDE

    amount = fields.Float(allow_none=True)
    unit = fields.String(
        allow_none=True,
        load_default=None,
        validate=lambda a: a is None or len(a) <= 32,
    )
