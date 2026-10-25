import React, { useEffect } from 'react';
import { Toaster, toast } from 'sonner';

export { toast };

export default function AdminToaster() {
  useEffect(() => {
    if (typeof window !== 'undefined') {
      (window as any).toast = toast;
    }
  }, []);

  return (
    <Toaster
      position="top-right"
      theme="dark"
      closeButton
      richColors
      toastOptions={{
        style: {
          background: '#181815',
          border: '1px solid rgba(181, 139, 85, 0.35)',
          color: '#f5f3ee',
          fontFamily: '"DM Sans", sans-serif',
          fontSize: '13.5px',
          boxShadow: '0 20px 45px rgba(0, 0, 0, 0.5), 0 0 20px rgba(181, 139, 85, 0.1)',
          borderRadius: '10px',
        },
      }}
    />
  );
}
