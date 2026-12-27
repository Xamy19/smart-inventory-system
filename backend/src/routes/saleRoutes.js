import { Router } from 'express';
import * as saleController from '../controllers/saleController.js';
import { authenticate } from '../middleware/auth.js';
import { authorize } from '../middleware/authorize.js';
import { validate } from '../middleware/validate.js';
import { createSaleSchema, idParamSchema } from '../utils/validators.js';

const router = Router();

router.use(authenticate);

router.get('/', authorize('admin', 'staff'), saleController.getSales);
router.get('/:id', authorize('admin', 'staff'), validate(idParamSchema, 'params'), saleController.getSale);
router.post('/', authorize('admin', 'staff'), validate(createSaleSchema), saleController.createSale);

export default router;
