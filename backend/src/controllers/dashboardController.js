import * as dashboardService from '../services/dashboardService.js';
import { asyncHandler } from '../utils/asyncHandler.js';
import { sendSuccess } from '../utils/response.js';

export const getSummary = asyncHandler(async (_req, res) => {
  const summary = await dashboardService.getDashboardSummary();
  return sendSuccess(res, {
    message: 'Dashboard summary retrieved successfully',
    data: summary,
  });
});

export const getMonthlySales = asyncHandler(async (req, res) => {
  const report = await dashboardService.getMonthlySalesReport(req.query);
  return sendSuccess(res, {
    message: 'Monthly sales report retrieved successfully',
    data: report,
  });
});

export const getLowStock = asyncHandler(async (req, res) => {
  const items = await dashboardService.getLowStockProducts(req.query);
  return sendSuccess(res, {
    message: 'Low stock products retrieved successfully',
    data: items,
  });
});
