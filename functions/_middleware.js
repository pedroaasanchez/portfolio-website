/**
 * This middleware function intercepts all requests to your Cloudflare Pages site.
 * It checks the hostname and redirects from the default *.pages.dev URL
 * to your custom domain.
 *
 * Documentation: https://developers.cloudflare.com/pages/functions/middleware/
 */

// --- CONFIGURATION ---
const customDomain = "pedrosanchez.dev";
const pagesDomain = "portfolio-v2-ega.pages.dev";
// --- END CONFIGURATION ---

export async function onRequest(context) {
  // Get the request object from the context
  const { request } = context;
  const url = new URL(request.url);

  // Check if the request is coming from the default pages.dev domain
  if (url.hostname === pagesDomain) {
    // Construct the new URL on your custom domain
    const newUrl = new URL(url.pathname, `https://${customDomain}`);
    
    // Preserve any query parameters
    newUrl.search = url.search;

    // Issue a 301 permanent redirect
    // This is best for SEO and tells browsers to update their caches.
    return Response.redirect(newUrl.toString(), 301);
  }

  // If the request is already on the custom domain,
  // continue to the requested asset without any changes.
  return await context.next();
}