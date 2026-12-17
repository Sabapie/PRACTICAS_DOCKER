# API P05 — Endpoints

**Acceso local:** `http://127.0.0.1:8080`

| Método y URL | Qué hace / cómo funciona | Entrada |
| :--- | :--- | :--- |
| `GET /api/users` | Devuelve los usuarios de la app. | Ninguna |
| `GET /api/products/favorites` | Lista productos con `is_favorite = true`. | Ninguna |
| `GET /api/products` | Lista todos los productos. | Ninguna |
| `POST /api/stores/{storeId}/products?name={name}&price={price}` | Crea un producto asociado a esa tienda. | Datos en la URL: `name` y `price` requeridos; `sku` y `description` opcionales. |
| `GET /api/localities/{localityId}/stores` | Lista las tiendas de la localidad indicada. | Ninguna |
| `PUT /api/products/{productId}/favorite` | Establece el favorito del producto en verdadero. | Ninguna |

> **Nota:** Las rutas consultan/modifican PostgreSQL pasando por servicio y repositorio. Favorito es una propiedad global del producto, no individual por usuario[cite: 1].

Ejemplo:

```text
POST http://127.0.0.1:8080/api/stores/2/products?name=Cafe%20molido&price=8.50&sku=CAF-02&description=Tueste%20medio
```