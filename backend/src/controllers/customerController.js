import * as customerService from '../services/customerService.js';
import { asyncHandler } from '../utils/asyncHandler.js';
import { sendSuccess } from '../utils/response.js';

export const getCustomers = asyncHandler(async (req, res) => {
  const customers = await customerService.listCustomers(req.query);
  return sendSuccess(res, {
    message: 'Customers retrieved successfully',
    data: customers,
  });
});

export const createCustomer = asyncHandler(async (req, res) => {
  const customer = await customerService.createCustomer(req.body);
  return sendSuccess(res, {
    statusCode: 201,
    message: 'Customer created successfully',
    data: customer,
  });
});
