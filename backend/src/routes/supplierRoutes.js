import { Router } from 'express';
import * as supplierController from '../controllers/supplierController.js';
import { authenticate } from '../middleware/auth.js';
import { authorize } from '../middleware/authorize.js';
import { validate } from '../middleware/validate.js';
import { createSupplierSchema } from '../utils/validators.js';

const router = Router();

router.use(authenticate);

router.get('/', authorize('admin', 'staff'), supplierController.getSuppliers);
router.post('/', authorize('admin'), validate(createSupplierSchema), supplierController.createSupplier);

export default router;
