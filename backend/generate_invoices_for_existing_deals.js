import mysql from 'mysql2/promise';
import { generateInvoicePdf } from './backend/utils/invoicePdf.js';
import { UserDetails } from './backend/models/User.js';

const db = mysql.createPool({
  host: 'localhost',
  user: 'root',
  password: 'password',
  database: 'crmdb'
});

async function generateInvoicesForExistingDeals() {
  try {
    console.log('Starting invoice generation for existing deals...');
    
    // Get all deals that have contact_id but no corresponding invoice
    const [deals] = await db.execute(`
      SELECT d.*, c.name as contact_name, c.email as contact_email, c.phone as contact_phone, c.address as contact_address
      FROM deals d
      LEFT JOIN userdetails c ON d.contact_id = c.id
      LEFT JOIN invoices i ON d.id = i.deal_id
      WHERE d.contact_id IS NOT NULL 
      AND i.id IS NULL
      ORDER BY d.id
    `);
    
    console.log(`Found ${deals.length} deals without invoices`);
    
    for (const deal of deals) {
      try {
        console.log(`Processing deal ${deal.id}: ${deal.title}`);
        
        // Generate invoice data
        const today = new Date();
        const invoice_number = `INV-${today.getFullYear()}${String(today.getMonth()+1).padStart(2,'0')}${String(today.getDate()).padStart(2,'0')}-${deal.id}`;
        const issue_date = today.toISOString().slice(0, 10);
        const due_date = new Date(today.getTime() + 30*24*60*60*1000).toISOString().slice(0, 10); // +30 days
        const amount = deal.value;
        const tax = Math.round(deal.value * 0.1 * 100) / 100; // 10% tax
        const total = Math.round((Number(amount) + Number(tax)) * 100) / 100;
        
        // Create invoice record
        const [invoiceResult] = await db.execute(
          'INSERT INTO invoices (invoice_number, deal_id, contact_id, issue_date, due_date, amount, tax, total, pdf_path) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
          [invoice_number, deal.id, deal.contact_id, issue_date, due_date, amount, tax, total, null]
        );
        
        const invoiceId = invoiceResult.insertId;
        
        // Generate PDF
        const client = {
          name: deal.contact_name,
          email: deal.contact_email,
          phone: deal.contact_phone,
          address: deal.contact_address
        };
        
        const invoice = {
          id: invoiceId,
          invoice_number,
          deal_id: deal.id,
          contact_id: deal.contact_id,
          issue_date,
          due_date,
          amount,
          tax,
          total
        };
        
        const pdf_path = generateInvoicePdf(invoice, client);
        
        // Update invoice with PDF path
        await db.execute('UPDATE invoices SET pdf_path = ? WHERE id = ?', [pdf_path, invoiceId]);
        
        // Create notification
        await db.execute(
          'INSERT INTO notifications (user_id, type, title, message, pdf_path, invoice_number, label, time, unread) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
          [
            deal.contact_id,
            'invoice',
            'New Invoice',
            `Your invoice for deal "${deal.title}" is ready.`,
            pdf_path,
            invoice_number,
            `Invoice ${invoice_number}`,
            new Date().toISOString().slice(0, 19).replace('T', ' '),
            1
          ]
        );
        
        console.log(`✅ Generated invoice ${invoice_number} for deal ${deal.id}`);
        
      } catch (error) {
        console.error(`❌ Error processing deal ${deal.id}:`, error.message);
      }
    }
    
    console.log('Invoice generation completed!');
    
  } catch (error) {
    console.error('Error:', error);
  } finally {
    await db.end();
  }
}

generateInvoicesForExistingDeals(); 