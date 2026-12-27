import * as purchaseService from '../services/purchaseService.js';
import { asyncHandler } from '../utils/asyncHandler.js';
import { sendSuccess } from '../utils/response.js';

export const getPurchases = asyncHandler(async (req, res) => {
  const { items, meta } = await purchaseService.listPurchases(req.query);
  return sendSuccess(res, {
    message: 'Purchases retrieved successfully',
    data: items,
    meta,
  });
});

export const createPurchase = asyncHandler(async (req, res) => {
  const purchase = await purchaseService.createPurchase(req.body, req.user.user_id);
  return sendSuccess(res, {
    statusCode: 201,
    message: 'Purchase completed successfully',
    data: purchase,
  });
});
