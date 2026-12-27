import { Router } from 'express';
import * as categoryController from '../controllers/categoryController.js';
import { authenticate } from '../middleware/auth.js';
import { authorize } from '../middleware/authorize.js';
import { validate } from '../middleware/validate.js';
import { createCategorySchema } from '../utils/validators.js';

const router = Router();

router.use(authenticate);

router.get('/', authorize('admin', 'staff'), categoryController.getCategories);
router.post('/', authorize('admin'), validate(createCategorySchema), categoryController.createCategory);

export default router;
