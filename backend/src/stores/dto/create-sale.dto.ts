import { Type } from 'class-transformer';
import {
  ArrayNotEmpty,
  IsArray,
  IsNumber,
  IsOptional,
  IsString,
  Min,
  ValidateNested,
} from 'class-validator';

/// Une ligne de vente : produit, quantité, prix unitaire.
export class SaleLineDto {
  @IsString()
  product_id!: string;

  @IsNumber()
  @Min(0)
  qty!: number;

  @IsNumber()
  @Min(0)
  unit_price!: number;
}

/// Corps de POST /stores/:id/sales — encaissement caisse (POS).
export class CreateSaleDto {
  @IsArray()
  @ArrayNotEmpty()
  @ValidateNested({ each: true })
  @Type(() => SaleLineDto)
  lines!: SaleLineDto[];

  @IsOptional()
  @IsNumber()
  @Min(0)
  discount?: number;

  @IsString()
  payment_method!: string; // cash | card | mobile_money | credit

  @IsOptional()
  @IsString()
  cashier_id?: string;

  @IsOptional()
  @IsString()
  client_id?: string;

  /// Id local fourni par l'app (« LOC-… ») pour l'idempotence de la synchro.
  @IsOptional()
  @IsString()
  id?: string;
}
