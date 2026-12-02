import { useEffect, useState } from 'react'
import { Link, useParams } from 'react-router-dom'

import {
  getInventory,
  adjustStock,
  updateStockThreshold,
} from '../../api/inventories'

import ErrorAlert from '../common/ErrorAlert'
import Loader from '../common/Loader'

import StockStatusBadge from './StockStatusBadge'
import StockAdjustmentForm from './StockAdjustmentForm'
import StockThresholdForm from './StockThresholdForm'
import InventoryMovements from './InventoryMovements'

import '../../styles/inventory.css'

export default function InventoryDetails({
  isAdmin = false,
}) {
  const { id } = useParams()

  const [inventory, setInventory] = useState(null)
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState('')
  const [message, setMessage] = useState('')
  const [revision, setRevision] = useState(0)

  useEffect(() => {
    let active = true

    async function loadInventory() {
      setLoading(true)
      setError('')
      setMessage('')
      setInventory(null)

      try {
        const response = await getInventory(id)

        if (active) {
          setInventory(response.inventory)
        }
      } catch (error) {
        if (active) {
          setError(error.message)
        }
      } finally {
        if (active) {
          setLoading(false)
        }
      }
    }

    loadInventory()

    return () => {
      active = false
    }
  }, [id])

  async function handleAdjustment(adjustment) {
    setMessage('')

    const response = await adjustStock(
      id,
      adjustment,
    )

    setInventory(response.inventory)
    setMessage(response.message)
    setRevision(previous => previous + 1)
  }

  async function handleThresholdUpdate(threshold) {
    setMessage('')

    const response = await updateStockThreshold(
      id,
      threshold,
    )

    setInventory(response.inventory)
    setMessage(response.message)
  }

  const backPath = isAdmin
    ? '/admin/inventory'
    : '/vendor/inventory'

  if (loading) {
    return (
      <div className="container py-4">
        <Loader />
      </div>
    )
  }

  if (error || !inventory) {
    return (
      <div className="container py-4">
        <ErrorAlert
          message={error || 'Inventory not found'}
        />

        <Link
          to={backPath}
          className="btn btn-outline-secondary"
        >
          Back to Inventory
        </Link>
      </div>
    )
  }

  const statistics = [
    {
      label: 'Total Stock',
      value: inventory.quantity,
      className: 'text-primary',
    },
    {
      label: 'Reserved Stock',
      value: inventory.reserved_quantity,
      className: 'text-warning',
    },
    {
      label: 'Available Stock',
      value: inventory.available_quantity,
      className: 'text-success',
    },
    {
      label: 'Low-stock Threshold',
      value: inventory.low_stock_threshold,
      className: 'text-secondary',
    },
  ]

  return (
    <div className="container py-4">
      <Link
        to={backPath}
        className="btn btn-outline-secondary btn-sm mb-4"
      >
        Back to Inventory
      </Link>

      <div className="d-flex flex-wrap align-items-start justify-content-between gap-3 mb-4">
        <div>
          <h1 className="h3">
            {inventory.product.name}
          </h1>

          <p className="text-muted mb-1">
            SKU: {inventory.product.sku}
          </p>

          {isAdmin && (
            <p className="text-muted mb-0">
              Vendor: {inventory.vendor.store_name}
            </p>
          )}
        </div>

        <StockStatusBadge
          status={inventory.stock_status}
        />
      </div>

      {message && (
        <div
          className="alert alert-success"
          role="status"
        >
          {message}
        </div>
      )}

      <div className="row g-3 mb-4">
        {statistics.map(statistic => (
          <div
            className="col-6 col-lg-3"
            key={statistic.label}
          >
            <div className="card shadow-sm h-100">
              <div className="card-body">
                <p className="text-muted mb-2">
                  {statistic.label}
                </p>

                <div
                  className={`inventory-stat-value ${statistic.className}`}
                >
                  {statistic.value}
                </div>
              </div>
            </div>
          </div>
        ))}
      </div>

      {!isAdmin && (
        <div className="row g-4">
          <div className="col-lg-6">
            <StockAdjustmentForm
              key={`adjustment-${inventory.id}`}
              inventory={inventory}
              onSubmit={handleAdjustment}
            />
          </div>

          <div className="col-lg-6">
            <StockThresholdForm
              key={`threshold-${inventory.id}`}
              inventory={inventory}
              onSubmit={handleThresholdUpdate}
            />
          </div>
        </div>
      )}

      {isAdmin && (
        <div className="alert alert-info">
          Inventory monitoring is read-only for administrators.
        </div>
      )}

      <InventoryMovements
        key={`${inventory.id}-${revision}`}
        inventoryId={inventory.id}
        revision={revision}
      />
    </div>
  )
}