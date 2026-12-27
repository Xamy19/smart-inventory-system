import { Router } from 'express';
import * as productController from '../controllers/productController.js';
import { authenticate } from '../middleware/auth.js';
import { authorize } from '../middleware/authorize.js';
import { validate } from '../middleware/validate.js';
import { createProductSchema, idParamSchema, updateProductSchema } from '../utils/validators.js';

const router = Router();

router.use(authenticate);

router.get('/', authorize('admin', 'staff'), productController.getProducts);
router.get('/:id', authorize('admin', 'staff'), validate(idParamSchema, 'params'), productController.getProduct);
router.post('/', authorize('admin'), validate(createProductSchema), productController.createProduct);
router.put(
  '/:id',
  authorize('admin'),
  validate(idParamSchema, 'params'),
  validate(updateProductSchema),
  productController.updateProduct
);
router.delete('/:id', authorize('admin'), validate(idParamSchema, 'params'), productController.deleteProduct);

export default router;
