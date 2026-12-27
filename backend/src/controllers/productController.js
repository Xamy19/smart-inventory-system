import * as productService from '../services/productService.js';
import { asyncHandler } from '../utils/asyncHandler.js';
import { sendSuccess } from '../utils/response.js';

export const getProducts = asyncHandler(async (req, res) => {
  const { items, meta } = await productService.listProducts(req.query);
  return sendSuccess(res, {
    message: 'Products retrieved successfully',
    data: items,
    meta,
  });
});

export const getProduct = asyncHandler(async (req, res) => {
  const product = await productService.getProductById(req.params.id);
  return sendSuccess(res, {
    message: 'Product retrieved successfully',
    data: product,
  });
});

export const createProduct = asyncHandler(async (req, res) => {
  const product = await productService.createProduct(req.body, req.user.user_id);
  return sendSuccess(res, {
    statusCode: 201,
    message: 'Product created successfully',
    data: product,
  });
});

export const updateProduct = asyncHandler(async (req, res) => {
  const product = await productService.updateProduct(req.params.id, req.body, req.user.user_id);
  return sendSuccess(res, {
    message: 'Product updated successfully',
    data: product,
  });
});

export const deleteProduct = asyncHandler(async (req, res) => {
  await productService.deleteProduct(req.params.id, req.user.user_id);
  return sendSuccess(res, {
    message: 'Product deleted successfully',
    data: null,
  });
});
