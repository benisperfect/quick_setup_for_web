import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import type { ReactNode } from 'react';

let browserContext:
  | {
      queryClient: QueryClient;
    }
  | undefined;

export function getContext() {
  if (typeof window === 'undefined') {
    return {
      queryClient: new QueryClient(),
    };
  }

  if (!browserContext) {
    browserContext = {
      queryClient: new QueryClient(),
    };
  }

  return browserContext;
}

export function TanStackQueryProvider({
  children,
  queryClient,
}: {
  children: ReactNode;
  queryClient?: QueryClient;
}) {
  const resolvedQueryClient = queryClient ?? getContext().queryClient;

  return <QueryClientProvider client={resolvedQueryClient}>{children}</QueryClientProvider>;
}

export default TanStackQueryProvider;
