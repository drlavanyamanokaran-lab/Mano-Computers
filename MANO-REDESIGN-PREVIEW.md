# Mano retail redesign preview

## Scope
This is a draft branch, not production. The existing 183 records, logo, source catalogue, original brand URLs and photo audit remain intact. New responsive homepage, catalogue, model details, enquiry cart, compare, quote, bundle and offers pages. Search by brand/model/SKU/specification; category counts derive from actual listed rows. Four brochure records group alternative models; the shared configuration is retained rather than guessing exact differences.

## Verification
Pure JavaScript checks: 183 unique brand/model IDs; all 183 canonical detail links resolve; search prioritises exact model; brand/spec filters work; no false confirmed availability or promotional offers; sample lead validation and normalized mobile dedup in a dry run (one customer and two enquiries).

## Before production
- Historical listed prices are not approved selling prices. Confirm current retail price, tax treatment, warranty and availability.
- 5 exact photos absent; 23 series/uncertain photos intentionally omitted from the new shop. 125 model-linked photos still need visual/load/usage review (including old Brother listings). 30 model-matched source photos still require final rights/load check. Two further source photos were visually checked on exact model pages (83UR009JIN and X1607CA-MB350WS). Other missing items require confirmed full model IDs or source photographs. Legacy photo review remains in photo-review.html.
- Accessories/components/networking/CCTV have no verified model rows in this catalogue. Import real inventory, not competitor data. No sales history or approved offers supplied; bestsellers are not represented as sales.
- WhatsApp share generates exact model, configuration and canonical product URL; recipient-phone confirmation is required before changing it to a direct-chat link.
- The staff CSV tool (staff-catalogue.html) validates public catalogue changes and exports a review JSON; no live write, no auth credentials, no dealer or cost data. Do not use as a production admin panel. Central updates require secure staff authentication, authorisation and a server-side write workflow.
- Existing Supabase CRM schema inspected: RLS enabled on crm_staff, crm_customers, crm_contacts, crm_enquiries, crm_quotations, crm_followups; no records. No database change or production lead was created. Browser enquiry validates and prepares a message; CRM mapping uses source Other / Website preview, customer_requirement with exact models and configurations, status New. Test-only dry run deduplicates normalized phone. Before enabling live capture, implement a transactional, server-validated, idempotent backend (customer unique normalized mobile or reviewed migration), rate-limit and abuse protection, and configure staff ownership. Never expose service role keys, internal costs or dealer prices.
- No merge, production alias promotion or production deployment until Lavi approves.

## Product-first refinement
- Reduced homepage hero height, moved featured products ahead of brand panel, prioritised usable model-linked photos in default browsing and related products, and excluded empty categories from filter navigation. All 183 listings remain searchable.
- Corrected logo sizing and list image placement; improved compact card alignment and mobile controls; corrected photo-error captions.
- Re-tested core functions: all 183 canonical detail links resolve, exact SKU 83UR009JIN ranks first, seven groups represented in default results, Brother filter returns 34 records, confirmed-in-stock filter returns zero (unknown stock not misrepresented), fictional enquiry deduplicates normalized mobile (one customer/two enquiries in memory).
