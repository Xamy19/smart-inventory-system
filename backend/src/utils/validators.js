import { z } from 'zod';

const positiveInt = z.coerce.number().int().positive();
const nonNegInt = z.coerce.number().int().min(0);
const nonNegMoney = z.coerce.number().finite().min(0).max(999999999.99);

export const idParamSchema = z.object({
  id: positiveInt,
});

export const registerSchema = z.object({
  full_name: z.string().trim().min(2).max(100),
  email: z.string().trim().email().max(150).transform((v) => v.toLowerCase()),
  password: z.string().min(8).max(72),
});

export const loginSchema = z.object({
  email: z.string().trim().email().max(150).transform((v) => v.toLowerCase()),
  password: z.string().min(1).max(72),
});

export const createProductSchema = z.object({
  sku: z.string().trim().min(2).max(50),
  product_name: z.string().trim().min(2).max(150),
  category_id: positiveInt,
  supplier_id: positiveInt.nullable().optional(),
  description: z.string().trim().max(2000).nullable().optional(),
  unit: z.string().trim().min(1).max(30).default('pcs'),
  cost_price: nonNegMoney,
  selling_price: nonNegMoney,
  initial_stock: nonNegInt.default(0),
  reorder_level: nonNegInt.default(10),
});

export const updateProductSchema = z
  .object({
    sku: z.string().trim().min(2).max(50).optional(),
    product_name: z.string().trim().min(2).max(150).optional(),
    category_id: positiveInt.optional(),
    supplier_id: positiveInt.nullable().optional(),
    description: z.string().trim().max(2000).nullable().optional(),
    unit: z.string().trim().min(1).max(30).optional(),
    cost_price: nonNegMoney.optional(),
    selling_price: nonNegMoney.optional(),
    stock_qty: nonNegInt.optional(),
    reorder_level: nonNegInt.optional(),
    is_active: z.coerce.number().int().min(0).max(1).optional(),
  })
  .refine((obj) => Object.keys(obj).length > 0, {
    message: 'At least one field must be provided for update',
  });

export const createCategorySchema = z.object({
  category_name: z.string().trim().min(2).max(100),
  description: z.string().trim().max(255).nullable().optional(),
});

export const createSupplierSchema = z.object({
  company_name: z.string().trim().min(2).max(150),
  contact_name: z.string().trim().min(2).max(100),
  email: z.string().trim().email().max(150).transform((v) => v.toLowerCase()),
  phone: z.string().trim().min(5).max(30),
  address: z.string().trim().max(255).nullable().optional(),
  city: z.string().trim().max(100).nullable().optional(),
  country: z.string().trim().min(2).max(100).default('Bangladesh'),
});

export const createCustomerSchema = z.object({
  full_name: z.string().trim().min(2).max(120),
  email: z.string().trim().email().max(150).transform((v) => v.toLowerCase()).nullable().optional(),
  phone: z.string().trim().min(5).max(30),
  address: z.string().trim().max(255).nullable().optional(),
  city: z.string().trim().max(100).nullable().optional(),
});

export const createPurchaseSchema = z.object({
  invoice_number: z.string().trim().min(3).max(50).optional(),
  supplier_id: positiveInt,
  purchase_date: z.string().datetime({ offset: true }).or(z.string().regex(/^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}:\d{2})?$/)).optional(),
  notes: z.string().trim().max(255).nullable().optional(),
  items: z
    .array(
      z.object({
        product_id: positiveInt,
        quantity: positiveInt,
        unit_cost: nonNegMoney,
      })
    )
    .min(1, 'At least one purchase item is required'),
});

export const createSaleSchema = z.object({
  invoice_number: z.string().trim().min(3).max(50).optional(),
  customer_id: positiveInt.nullable().optional(),
  sale_date: z.string().datetime({ offset: true }).or(z.string().regex(/^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}:\d{2})?$/)).optional(),
  payment_method: z.enum(['CASH', 'CARD', 'MOBILE_BANKING', 'BANK_TRANSFER']).default('CASH'),
  discount_amount: nonNegMoney.default(0),
  tax_amount: nonNegMoney.default(0),
  notes: z.string().trim().max(255).nullable().optional(),
  items: z
    .array(
      z.object({
        product_id: positiveInt,
        quantity: positiveInt,
        unit_price: nonNegMoney.optional(),
      })
    )
    .min(1, 'At least one sale item is required'),
});
