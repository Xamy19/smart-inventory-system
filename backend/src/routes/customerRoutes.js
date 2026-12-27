import { Router } from 'express';
import * as customerController from '../controllers/customerController.js';
import { authenticate } from '../middleware/auth.js';
import { authorize } from '../middleware/authorize.js';
import { validate } from '../middleware/validate.js';
import { createCustomerSchema } from '../utils/validators.js';

const router = Router();

router.use(authenticate);

router.get('/', authorize('admin', 'staff'), customerController.getCustomers);
router.post('/', authorize('admin', 'staff'), validate(createCustomerSchema), customerController.createCustomer);

export default router;
