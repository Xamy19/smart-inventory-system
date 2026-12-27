import * as supplierService from '../services/supplierService.js';
import { asyncHandler } from '../utils/asyncHandler.js';
import { sendSuccess } from '../utils/response.js';

export const getSuppliers = asyncHandler(async (req, res) => {
  const suppliers = await supplierService.listSuppliers(req.query);
  return sendSuccess(res, {
    message: 'Suppliers retrieved successfully',
    data: suppliers,
  });
});

export const createSupplier = asyncHandler(async (req, res) => {
  const supplier = await supplierService.createSupplier(req.body);
  return sendSuccess(res, {
    statusCode: 201,
    message: 'Supplier created successfully',
    data: supplier,
  });
});
