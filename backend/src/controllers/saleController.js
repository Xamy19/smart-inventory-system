import * as saleService from '../services/saleService.js';
import { asyncHandler } from '../utils/asyncHandler.js';
import { sendSuccess } from '../utils/response.js';

export const getSales = asyncHandler(async (req, res) => {
  const { items, meta } = await saleService.listSales(req.query);
  return sendSuccess(res, {
    message: 'Sales retrieved successfully',
    data: items,
    meta,
  });
});

export const getSale = asyncHandler(async (req, res) => {
  const sale = await saleService.getSaleById(req.params.id);
  return sendSuccess(res, {
    message: 'Sale retrieved successfully',
    data: sale,
  });
});

export const createSale = asyncHandler(async (req, res) => {
  const sale = await saleService.createSale(req.body, req.user.user_id);
  return sendSuccess(res, {
    statusCode: 201,
    message: 'Sale completed successfully',
    data: sale,
  });
});
