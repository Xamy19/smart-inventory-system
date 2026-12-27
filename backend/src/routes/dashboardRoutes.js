import { Router } from 'express';
import * as dashboardController from '../controllers/dashboardController.js';
import { authenticate } from '../middleware/auth.js';
import { authorize } from '../middleware/authorize.js';

const router = Router();

router.use(authenticate);
router.use(authorize('admin', 'staff'));

router.get('/summary', dashboardController.getSummary);
router.get('/monthly-sales', dashboardController.getMonthlySales);
router.get('/low-stock', dashboardController.getLowStock);

export default router;
