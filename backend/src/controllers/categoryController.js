import * as categoryService from '../services/categoryService.js';
import { asyncHandler } from '../utils/asyncHandler.js';
import { sendSuccess } from '../utils/response.js';

export const getCategories = asyncHandler(async (_req, res) => {
  const categories = await categoryService.listCategories();
  return sendSuccess(res, {
    message: 'Categories retrieved successfully',
    data: categories,
  });
});

export const createCategory = asyncHandler(async (req, res) => {
  const category = await categoryService.createCategory(req.body);
  return sendSuccess(res, {
    statusCode: 201,
    message: 'Category created successfully',
    data: category,
  });
});
