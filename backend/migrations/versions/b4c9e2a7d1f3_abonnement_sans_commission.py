"""abonnement sans commission

SunShare vit de l'abonnement : plus de commission sur l'énergie. Les relevés passent de
brut / commission / net à énergie / acheminement / total (total = énergie + acheminement).

Revision ID: b4c9e2a7d1f3
Revises: e702eb10c97f
Create Date: 2026-12-02 10:00:00.000000

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa


# revision identifiers, used by Alembic.
revision: str = 'b4c9e2a7d1f3'
down_revision: Union[str, Sequence[str], None] = 'e702eb10c97f'
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    """Upgrade schema."""
    # Un relevé émis est figé (montants et PDF archivé) : on ne le réécrit pas en silence
    issued_with_commission = op.get_bind().scalar(sa.text(
        "SELECT count(*) FROM statements WHERE status = 'issued' AND commission_eur <> 0"
    ))
    if issued_with_commission:
        raise RuntimeError(
            f"{issued_with_commission} relevé(s) émis avec une commission : à traiter à la main "
            "(avoir) avant cette migration"
        )

    op.drop_constraint('ck_loops_commission_below_price', 'loops', type_='check')
    op.drop_column('loops', 'commission_eur_kwh')

    op.drop_constraint('ck_statements_amounts', 'statements', type_='check')
    op.alter_column('statements', 'gross_eur', new_column_name='energy_eur')
    op.alter_column('statements', 'net_eur', new_column_name='total_eur')
    # Ancien brut du consommateur = énergie + acheminement ; producteur : acheminement nul
    op.execute("UPDATE statements SET energy_eur = energy_eur - network_fee_eur")
    op.execute("UPDATE statements SET total_eur = energy_eur + network_fee_eur")
    op.drop_column('statements', 'commission_eur')
    op.drop_column('statements', 'commission_eur_kwh')
    op.create_check_constraint(
        'ck_statements_amounts', 'statements', 'total_eur = energy_eur + network_fee_eur'
    )


def downgrade() -> None:
    """Downgrade schema."""
    op.drop_constraint('ck_statements_amounts', 'statements', type_='check')
    op.add_column('statements', sa.Column(
        'commission_eur_kwh', sa.Numeric(precision=6, scale=4), nullable=False, server_default='0'
    ))
    op.add_column('statements', sa.Column(
        'commission_eur', sa.Numeric(precision=12, scale=2), nullable=False, server_default='0'
    ))
    op.alter_column('statements', 'commission_eur_kwh', server_default=None)
    op.alter_column('statements', 'commission_eur', server_default=None)
    op.alter_column('statements', 'energy_eur', new_column_name='gross_eur')
    op.alter_column('statements', 'total_eur', new_column_name='net_eur')
    op.execute("UPDATE statements SET gross_eur = gross_eur + network_fee_eur")
    op.create_check_constraint(
        'ck_statements_amounts', 'statements', 'gross_eur = commission_eur + net_eur'
    )

    op.add_column('loops', sa.Column(
        'commission_eur_kwh', sa.Numeric(precision=6, scale=4), nullable=False, server_default='0'
    ))
    op.alter_column('loops', 'commission_eur_kwh', server_default=None)
    op.create_check_constraint(
        'ck_loops_commission_below_price', 'loops',
        'commission_eur_kwh >= 0 AND commission_eur_kwh < price_eur_kwh',
    )
