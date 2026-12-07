module BreadcrumbsHelper
  def storefront_breadcrumbs
    crumbs = [ [ "Home", root_path ] ]

    case controller_name
    when "products"
      if action_name == "show" && @product
        crumbs << [ @product.category.name, category_path(@product.category) ]
        crumbs << [ @product.name, nil ]
      elsif action_name == "search"
        crumbs << [ "Shop", products_path ]
        crumbs << [ "Search Results", nil ]
      elsif request.path != root_path
        crumbs << [ "Shop", nil ]
      end
    when "categories"
      if action_name == "show" && @category
        crumbs << [ "Categories", categories_path ]
        crumbs << [ @category.name, nil ]
      else
        crumbs << [ "Categories", nil ]
      end
    when "carts"
      crumbs << [ "Shopping Bag", nil ]
    when "checkouts"
      crumbs << [ "Shopping Bag", cart_path ]
      crumbs << [ "Checkout", nil ]
    when "orders"
      if action_name == "show"
        crumbs << [ "My Orders", orders_path ]
        crumbs << [ "Order Details", nil ]
      else
        crumbs << [ "My Orders", nil ]
      end
    when "pages"
      crumbs << [ action_name.titleize, nil ]
    when "sessions"
      crumbs << [ "Sign In", nil ]
    when "registrations"
      crumbs << [ action_name == "edit" ? "My Account" : "Register", nil ]
    end

    crumbs
  end
end
