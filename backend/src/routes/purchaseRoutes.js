import { Router } from 'express';
import * as purchaseController from '../controllers/purchaseController.js';
import { authenticate } from '../middleware/auth.js';
import { authorize } from '../middleware/authorize.js';
import { validate } from '../middleware/validate.js';
import { createPurchaseSchema } from '../utils/validators.js';

const router = Router();

router.use(authenticate);

router.get('/', authorize('admin', 'staff'), purchaseController.getPurchases);
router.post('/', authorize('admin'), validate(createPurchaseSchema), purchaseController.createPurchase);

export default router;
