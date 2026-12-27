import { useEffect, useState } from 'react';
import Modal from '../common/Modal';
import Alert from '../common/Alert';
import { createProduct, updateProduct } from '../../services/productService';
import { getErrorMessage } from '../../utils/errors';

const EMPTY_FORM = {
  sku: '',
  product_name: '',
  category_id: '',
  supplier_id: '',
  description: '',
  unit: 'pcs',
  cost_price: '',
  selling_price: '',
  initial_stock: '0',
  stock_qty: '0',
  reorder_level: '10',
  is_active: '1',
};

export default function ProductFormModal({ open, onClose, product, categories = [], suppliers = [], onSaved }) {
  const isEdit = Boolean(product);
  const [form, setForm] = useState(EMPTY_FORM);
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState('');

  useEffect(() => {
    if (!open) return;
    setError('');
    if (product) {
      setForm({
        sku: product.sku || '',
        product_name: product.product_name || '',
        category_id: product.category_id ? String(product.category_id) : '',
        supplier_id: product.supplier_id ? String(product.supplier_id) : '',
        description: product.description || '',
        unit: product.unit || 'pcs',
        cost_price: String(product.cost_price ?? ''),
        selling_price: String(product.selling_price ?? ''),
        initial_stock: '0',
        stock_qty: String(product.stock_qty ?? 0),
        reorder_level: String(product.reorder_level ?? 10),
        is_active: String(product.is_active ?? 1),
      });
    } else {
      setForm({
        ...EMPTY_FORM,
        category_id: categories[0]?.category_id ? String(categories[0].category_id) : '',
      });
    }
  }, [open, product, categories]);

  const handleChange = (e) => {
    const { name, value } = e.target;
    setForm((prev) => ({ ...prev, [name]: value }));
  };

  const costNum = Number(form.cost_price);
  const sellNum = Number(form.selling_price);
  const showMarginWarning =
    form.cost_price !== '' && form.selling_price !== '' && Number.isFinite(costNum) && Number.isFinite(sellNum) && sellNum < costNum;
  const stockChanged = isEdit && Number(form.stock_qty) !== Number(product?.stock_qty);

  const handleSubmit = async (e) => {
    e.preventDefault();
    setError('');

    if (!form.sku.trim() || !form.product_name.trim() || !form.category_id) {
      setError('SKU, Product Name, and Category are required.');
      return;
    }

    setSubmitting(true);
    try {
      if (isEdit) {
        const payload = {
          sku: form.sku.trim(),
          product_name: form.product_name.trim(),
          category_id: Number(form.category_id),
          supplier_id: form.supplier_id ? Number(form.supplier_id) : null,
          description: form.description.trim() ? form.description.trim() : null,
          unit: form.unit.trim() || 'pcs',
          cost_price: Number(form.cost_price),
          selling_price: Number(form.selling_price),
          stock_qty: Number(form.stock_qty),
          reorder_level: Number(form.reorder_level),
          is_active: Number(form.is_active),
        };
        const updated = await updateProduct(product.product_id, payload);
        onSaved?.(updated, 'updated');
      } else {
        const payload = {
          sku: form.sku.trim(),
          product_name: form.product_name.trim(),
          category_id: Number(form.category_id),
          supplier_id: form.supplier_id ? Number(form.supplier_id) : null,
          description: form.description.trim() ? form.description.trim() : null,
          unit: form.unit.trim() || 'pcs',
          cost_price: Number(form.cost_price),
          selling_price: Number(form.selling_price),
          initial_stock: Number(form.initial_stock || 0),
          reorder_level: Number(form.reorder_level || 10),
        };
        const created = await createProduct(payload);
        onSaved?.(created, 'created');
      }
      onClose();
    } catch (err) {
      setError(getErrorMessage(err));
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <Modal
      open={open}
      onClose={submitting ? undefined : onClose}
      title={isEdit ? `Edit Product — ${product.sku}` : 'Add New Product'}
      subtitle={
        isEdit
          ? 'Updates are logged automatically in audit_logs.'
          : 'Creates the product via add_product stored procedure and records opening stock.'
      }
      size="lg"
      footer={
        <>
          <button type="button" className="btn-secondary" onClick={onClose} disabled={submitting}>
            Cancel
          </button>
          <button type="submit" form="product-form" className="btn-primary" disabled={submitting}>
            {submitting ? 'Saving...' : isEdit ? 'Save Changes' : 'Create Product'}
          </button>
        </>
      }
    >
      <form id="product-form" onSubmit={handleSubmit} className="space-y-4">
        {error && <Alert type="error">{error}</Alert>}

        <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
          <div>
            <label className="label" htmlFor="sku">
              SKU *
            </label>
            <input
              id="sku"
              name="sku"
              className="input"
              value={form.sku}
              onChange={handleChange}
              placeholder="e.g., LAP-099"
              required
              minLength={2}
              maxLength={50}
            />
          </div>
          <div>
            <label className="label" htmlFor="unit">
              Unit *
            </label>
            <input
              id="unit"
              name="unit"
              className="input"
              value={form.unit}
              onChange={handleChange}
              placeholder="pcs, box, set, pack"
              required
              maxLength={30}
            />
          </div>
        </div>

        <div>
          <label className="label" htmlFor="product_name">
            Product Name *
          </label>
          <input
            id="product_name"
            name="product_name"
            className="input"
            value={form.product_name}
            onChange={handleChange}
            placeholder="e.g., Dell XPS 13"
            required
            minLength={2}
            maxLength={150}
          />
        </div>

        <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
          <div>
            <label className="label" htmlFor="category_id">
              Category *
            </label>
            <select
              id="category_id"
              name="category_id"
              className="input"
              value={form.category_id}
              onChange={handleChange}
              required
            >
              <option value="">Select category...</option>
              {categories.map((cat) => (
                <option key={cat.category_id} value={cat.category_id}>
                  {cat.category_name}
                </option>
              ))}
            </select>
          </div>
          <div>
            <label className="label" htmlFor="supplier_id">
              Preferred Supplier
            </label>
            <select
              id="supplier_id"
              name="supplier_id"
              className="input"
              value={form.supplier_id}
              onChange={handleChange}
            >
              <option value="">None (optional)</option>
              {suppliers.map((sup) => (
                <option key={sup.supplier_id} value={sup.supplier_id}>
                  {sup.company_name}
                </option>
              ))}
            </select>
          </div>
        </div>

        <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
          <div>
            <label className="label" htmlFor="cost_price">
              Cost Price *
            </label>
            <input
              id="cost_price"
              name="cost_price"
              type="number"
              min="0"
              step="0.01"
              className="input"
              value={form.cost_price}
              onChange={handleChange}
              required
            />
          </div>
          <div>
            <label className="label" htmlFor="selling_price">
              Selling Price *
            </label>
            <input
              id="selling_price"
              name="selling_price"
              type="number"
              min="0"
              step="0.01"
              className="input"
              value={form.selling_price}
              onChange={handleChange}
              required
            />
          </div>
        </div>

        {showMarginWarning && (
          <Alert type="warning">
            Selling price is lower than cost price (negative unit margin).
          </Alert>
        )}

        <div className="grid grid-cols-1 gap-4 sm:grid-cols-3">
          {isEdit ? (
            <div>
              <label className="label" htmlFor="stock_qty">
                Current Stock *
              </label>
              <input
                id="stock_qty"
                name="stock_qty"
                type="number"
                min="0"
                step="1"
                className="input"
                value={form.stock_qty}
                onChange={handleChange}
                required
              />
            </div>
          ) : (
            <div>
              <label className="label" htmlFor="initial_stock">
                Initial Stock
              </label>
              <input
                id="initial_stock"
                name="initial_stock"
                type="number"
                min="0"
                step="1"
                className="input"
                value={form.initial_stock}
                onChange={handleChange}
              />
            </div>
          )}

          <div>
            <label className="label" htmlFor="reorder_level">
              Reorder Level *
            </label>
            <input
              id="reorder_level"
              name="reorder_level"
              type="number"
              min="0"
              step="1"
              className="input"
              value={form.reorder_level}
              onChange={handleChange}
              required
            />
          </div>

          {isEdit && (
            <div>
              <label className="label" htmlFor="is_active">
                Status
              </label>
              <select
                id="is_active"
                name="is_active"
                className="input"
                value={form.is_active}
                onChange={handleChange}
              >
                <option value="1">Active</option>
                <option value="0">Inactive</option>
              </select>
            </div>
          )}
        </div>

        {stockChanged && (
          <Alert type="warning">
            Changing stock directly from <strong>{product.stock_qty}</strong> to{' '}
            <strong>{form.stock_qty}</strong> will automatically record a manual{' '}
            <code>ADJUSTMENT</code> entry in <code>stock_movements</code>. Use Purchases/Sales for
            normal stock changes.
          </Alert>
        )}

        <div>
          <label className="label" htmlFor="description">
            Description
          </label>
          <textarea
            id="description"
            name="description"
            rows={3}
            className="input"
            value={form.description}
            onChange={handleChange}
            placeholder="Optional product specifications or notes"
            maxLength={2000}
          />
        </div>
      </form>
    </Modal>
  );
}
