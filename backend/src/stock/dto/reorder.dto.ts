import { IsNumber, IsPositive } from 'class-validator';

/// Corps de POST /stock/:id/reorder — quantité à réapprovisionner.
export class ReorderDto {
  @IsNumber()
  @IsPositive()
  quantity!: number;
}
